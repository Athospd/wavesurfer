// htmlwidget binding for wavesurfer.js 8.x
//
// wavesurfer.js >= 7 is a complete rewrite of the 3.x API this package was
// originally written against. This binding keeps the R-facing API (the ws_*
// functions and the Shiny inputs) stable and translates it to the new API:
//   * plugins are objects created with WaveSurfer.<Plugin>.create() and
//     registered with wsf.registerPlugin(); their events are emitted on the
//     plugin itself (e.g. regions.on('region-clicked')) instead of on wsf.
//   * the waveform lives in a shadow DOM, so styling of regions is done inline.
//   * the 'cursor' plugin is now the 'hover' plugin and the 'microphone'
//     plugin is now the 'record' plugin.

HTMLWidgets.widget({

  name: "wavesurfer",

  type: "output",

  factory: function(el, width, height) {

    var WAVE_HEIGHT = 128;
    var DRAG_REGION_COLOR = 'rgba(250, 200, 10, 0.5)';
    var ANNOTATION_COLOR = 'rgba(217, 0, 163, 0.5)';
    var RECORDING_SAMPLE_RATE = 16000;   // recordings are sent to R as 16 kHz mono 16-bit PCM WAV
    var REGION_EVENTS = [
      'region-initialized', 'region-created', 'region-update', 'region-updated',
      'region-removed', 'region-clicked', 'region-double-clicked', 'region-in',
      'region-out', 'region-content-changed'
    ];
    // event names of wavesurfer.js 3.x mapped to their 8.x equivalent
    var EVENT_ALIASES = {
      'region-click': 'region-clicked',
      'region-dblclick': 'region-double-clicked',
      'region-update-end': 'region-updated',
      'region-mouseenter': 'region-in',
      'region-mouseleave': 'region-out',
      'seek': 'seeking'
    };

    var elementId = el.id;
    var container = el;
    var settings = {};
    var audioUrl = null;
    var initialAnnotations = null;
    var isReady = false;
    var readyQueue = [];
    var insertingAnnotations = false;
    var selectedRegion = null;
    var disableDragSelection = null;
    var userHandlers = {};   // event name -> [{target, handler}] registered via ws_on
    var plugins = {
      regions: null,
      spectrogram: null,         // plugin added with ws_spectrogram()
      mainSpectrogram: null,     // spectrogram used by visualization = 'spectrogram'
      minimap: null,
      hover: null,
      timeline: null,
      record: null
    };

    // let plugins placed below the waveform (minimap, timeline, spectrogram)
    // push the following content down instead of overlapping it
    container.style.height = 'auto';

    var wsf = WaveSurfer.create({
      container: container,
      height: WAVE_HEIGHT
    });
    plugins.regions = wsf.registerPlugin(WaveSurfer.Regions.create());

    // ---------------------------------------------------------------------
    // helpers
    // ---------------------------------------------------------------------
    function send(name, value) {
      if (!HTMLWidgets.shinyMode || !window.Shiny) return;
      if (Shiny.setInputValue) {
        Shiny.setInputValue(elementId + name, value);
      } else {
        Shiny.onInputChange(elementId + name, value);
      }
    }

    // Convert a recorded blob (webm/opus, mp4, ...) to a WAV blob holding mono
    // 16-bit PCM at the given sample rate: the browser decodes the audio,
    // an OfflineAudioContext with 1 channel downmixes and resamples it.
    function toWavPCM16(blob, sampleRate) {
      var AudioCtx = window.AudioContext || window.webkitAudioContext;
      var ctx = new AudioCtx();
      return blob.arrayBuffer().then(function(buffer) {
        return ctx.decodeAudioData(buffer);
      }).then(function(decoded) {
        ctx.close();
        var length = Math.max(1, Math.ceil(decoded.duration * sampleRate));
        var offline = new OfflineAudioContext(1, length, sampleRate);
        var source = offline.createBufferSource();
        source.buffer = decoded;
        source.connect(offline.destination);
        source.start(0);
        return offline.startRendering();
      }).then(function(rendered) {
        var samples = rendered.getChannelData(0);
        var view = new DataView(new ArrayBuffer(44 + samples.length * 2));
        function writeString(offset, s) {
          for (var i = 0; i < s.length; i++) view.setUint8(offset + i, s.charCodeAt(i));
        }
        writeString(0, 'RIFF');
        view.setUint32(4, 36 + samples.length * 2, true);
        writeString(8, 'WAVE');
        writeString(12, 'fmt ');
        view.setUint32(16, 16, true);              // size of the fmt chunk
        view.setUint16(20, 1, true);               // PCM
        view.setUint16(22, 1, true);               // mono
        view.setUint32(24, sampleRate, true);
        view.setUint32(28, sampleRate * 2, true);  // byte rate
        view.setUint16(32, 2, true);               // block align
        view.setUint16(34, 16, true);              // bits per sample
        writeString(36, 'data');
        view.setUint32(40, samples.length * 2, true);
        for (var i = 0, offset = 44; i < samples.length; i++, offset += 2) {
          var s = Math.max(-1, Math.min(1, samples[i]));
          view.setInt16(offset, s < 0 ? s * 0x8000 : s * 0x7FFF, true);
        }
        return new Blob([view], {type: 'audio/wav'});
      }, function(err) {
        ctx.close();
        throw err;
      });
    }

    function isNumber(x) {
      return typeof x === 'number' && !isNaN(x);
    }

    // run fn now if audio is ready, otherwise once the 'ready' event fires
    function whenReady(fn) {
      if (isReady) {
        fn();
      } else {
        readyQueue.push(fn);
      }
    }

    function toPixels(x, fallback) {
      var n = parseFloat(x);
      return isNaN(n) ? fallback : n;
    }

    function dropNulls(obj) {
      var out = {};
      Object.keys(obj).forEach(function(k) {
        if (obj[k] !== null && obj[k] !== undefined) out[k] = obj[k];
      });
      return out;
    }

    // a data.frame comes either in column format (htmlwidgets/shiny) or as rows
    function toRows(df) {
      if (!df) return [];
      if (Array.isArray(df)) return df;
      return HTMLWidgets.dataframeToD3(df) || [];
    }

    // colormap: a name from colormaps.js (e.g. 'magma'), one of the builtin
    // spectrogram colormaps ('gray', 'igray', 'roseus') or a 256 x 3/4 matrix
    function resolveColorMap(colorMap) {
      if (colorMap === null || colorMap === undefined) return undefined;
      var map = colorMap;
      if (typeof colorMap === 'string') {
        if (typeof colormaps !== 'undefined' && colormaps[colorMap]) {
          map = colormaps[colorMap];
        } else {
          return colorMap;
        }
      }
      return map.map(function(rgb) {
        return [rgb[0], rgb[1], rgb[2], rgb.length > 3 ? rgb[3] : 1];
      });
    }

    function buildOptions(s) {
      var fitToContainer = s.fillParent && !s.scrollParent;
      var opts = {
        waveColor: s.waveColor,
        progressColor: s.progressColor,
        cursorColor: s.cursorColor,
        barWidth: s.barWidth,
        barGap: s.barGap,
        barHeight: s.barHeight,
        minPxPerSec: fitToContainer ? 0 : s.minPxPerSec,
        fillParent: s.fillParent,
        interact: s.interact,
        hideScrollbar: s.hideScrollbar,
        audioRate: s.audioRate,
        autoCenter: s.autoCenter,
        autoScroll: s.autoCenter,
        normalize: s.normalize,
        height: WAVE_HEIGHT
      };
      if (s.visualization === 'invisible') {
        opts.waveColor = 'transparent';
        opts.progressColor = 'transparent';
      } else if (s.visualization === 'spectrogram') {
        // the spectrogram plugin takes the place of the waveform
        opts.height = 0;
      }
      opts = dropNulls(opts);
      // barWidth = NULL means: draw a wave instead of bars
      if (opts.barWidth === undefined) opts.barWidth = 0;
      opts.splitChannels = s.splitChannels ? [] : undefined;
      return opts;
    }

    function setVisualization(visualization) {
      if (visualization === 'spectrogram') {
        if (!plugins.mainSpectrogram) {
          plugins.mainSpectrogram = wsf.registerPlugin(WaveSurfer.Spectrogram.create({
            height: WAVE_HEIGHT,
            labels: false,
            colorMap: resolveColorMap('magma')
          }));
        }
      } else if (plugins.mainSpectrogram) {
        wsf.unregisterPlugin(plugins.mainSpectrogram);
        plugins.mainSpectrogram = null;
      }
    }

    // ---------------------------------------------------------------------
    // regions
    // ---------------------------------------------------------------------
    function labelElement(label) {
      var div = document.createElement('div');
      div.textContent = label === null || label === undefined ? '' : String(label);
      div.style.color = 'white';
      div.style.padding = '3px 6px';
      div.style.whiteSpace = 'nowrap';
      div.style.overflow = 'hidden';
      div.style.textOverflow = 'ellipsis';
      div.title = div.textContent;
      div.style.textShadow = '-1px -1px 0 #999, 1px -1px 0 #999, -1px 1px 0 #999, 1px 1px 0 #999';
      return div;
    }

    function setRegionLabel(region, label) {
      region.data = region.data || {};
      region.data.label = label === null || label === undefined ? '' : String(label);
      region.setContent(labelElement(region.data.label));
    }

    function getRegionData(region) {
      var data = region.data || {};
      var audioId = data.audio_id !== undefined && data.audio_id !== null ? data.audio_id : audioUrl;
      return {
        audio_id: audioId === null || audioId === undefined ? '' : String(audioId),
        region_id: region.id,
        start: region.start,
        end: region.end,
        label: data.label === null || data.label === undefined ? '' : String(data.label)
      };
    }

    function getRegionsData() {
      return JSON.stringify(plugins.regions.getRegions().map(getRegionData));
    }

    function syncRegions() {
      send('_regions:regionsDF', getRegionsData());
      if (selectedRegion) {
        send('_selected_region:regionsDF', JSON.stringify(getRegionData(selectedRegion)));
      }
    }

    function insertAnnotations(annotations) {
      var rows = toRows(annotations);
      insertingAnnotations = true;
      try {
        rows.forEach(function(row) {
          if (!isNumber(row.start)) return;
          var params = {
            start: row.start,
            end: isNumber(row.end) ? row.end : row.start,
            color: row.color || ANNOTATION_COLOR
          };
          if (row.region_id !== null && row.region_id !== undefined) {
            params.id = String(row.region_id);
          }
          var region = plugins.regions.addRegion(params);
          region.data = {audio_id: row.audio_id};
          setRegionLabel(region, row.label);
        });
      } finally {
        insertingAnnotations = false;
      }
      syncRegions();
    }

    function highlightRegion(region, on) {
      if (!region || !region.element) return;
      region.element.style.border = on ? '1px solid rgb(86, 180, 239)' : '';
      region.element.style.boxShadow = on ?
        '0 1px 3px rgba(0, 0, 0, 0.05) inset, 0 0 8px rgba(82, 168, 236, 0.6)' : '';
    }

    function selectRegion(region) {
      highlightRegion(selectedRegion, false);
      selectedRegion = region;
      highlightRegion(region, true);
      send('_selected_region:regionsDF', JSON.stringify(getRegionData(region)));
    }

    plugins.regions.on('region-created', function(region) {
      if (insertingAnnotations) return;
      // region created by the user with drag selection
      region.data = {audio_id: audioUrl, label: ''};
      selectRegion(region);
      syncRegions();
    });

    plugins.regions.on('region-updated', function() {
      syncRegions();
    });

    plugins.regions.on('region-removed', function(region) {
      if (selectedRegion === region) {
        selectedRegion = null;
        send('_selected_region:regionsDF', '{}');
      }
      syncRegions();
    });

    plugins.regions.on('region-clicked', function(region, e) {
      selectRegion(region);
    });

    plugins.regions.on('region-double-clicked', function(region, e) {
      region.remove();
    });

    // ---------------------------------------------------------------------
    // wavesurfer events
    // ---------------------------------------------------------------------
    wsf.on('load', function() {
      isReady = false;
    });

    wsf.on('ready', function() {
      isReady = true;
      selectedRegion = null;

      // add the regions passed by the user
      plugins.regions.clearRegions();
      insertAnnotations(initialAnnotations);

      // apply the calls which were waiting for the audio to be loaded
      var queue = readyQueue;
      readyQueue = [];
      queue.forEach(function(fn) {
        try { fn(); } catch (err) { console.error(err); }
      });

      send('_is_ready', true);
      send('_wave_color', wsf.options.waveColor);
      send('_progress_color', wsf.options.progressColor);
      send('_cursor_color', wsf.options.cursorColor);
      send('_background_color', container.style.backgroundColor || null);
      send('_is_playing', wsf.isPlaying());
      send('_volume', wsf.getVolume());
      send('_mute', wsf.getMuted());
      send('_duration', wsf.getDuration());
      send('_current_time', wsf.getCurrentTime());
      send('_playback_rate', wsf.getPlaybackRate());
      send('_regions:regionsDF', getRegionsData());
    });

    wsf.on('error', function(err) {
      console.error('wavesurfer: ', err);
    });

    wsf.on('finish', function() {
      send('_is_playing', wsf.isPlaying());
      send('_current_time', wsf.getCurrentTime());
    });

    wsf.on('interaction', function(newTime) {
      send('_current_time', newTime);
    });

    wsf.on('loading', function(percent) {
      send('_progress', percent);
    });

    wsf.on('play', function() {
      send('_is_playing', true);
    });

    wsf.on('pause', function() {
      send('_is_playing', false);
      send('_current_time', wsf.getCurrentTime());
    });

    wsf.on('seeking', function(currentTime) {
      var duration = wsf.getDuration();
      send('_current_time', currentTime);
      send('_progress', duration ? currentTime / duration : 0);
    });

    wsf.on('zoom', function(minPxPerSec) {
      send('_zoom', minPxPerSec);
    });

    var media = wsf.getMediaElement();
    if (media) {
      media.addEventListener('volumechange', function() {
        send('_volume', wsf.getVolume());
        send('_mute', wsf.getMuted());
      });
    }

    // play/pause with the spacebar (but not while typing in an input)
    window.addEventListener('keydown', function(event) {
      if (!settings.playPauseWithSpaceBar) return;
      if (event.keyCode !== 32 && event.key !== ' ') return;
      var target = event.target;
      if (target && (target.isContentEditable || /^(INPUT|TEXTAREA|SELECT|BUTTON)$/.test(target.tagName))) return;
      event.preventDefault();
      whenReady(function() { wsf.playPause(); });
    }, false);

    // ---------------------------------------------------------------------
    // widget
    // ---------------------------------------------------------------------
    var widget = {

      wsf: wsf,

      plugins: plugins,

      renderValue: function(x) {
        settings = x.settings || {};
        audioUrl = x.audio || null;
        initialAnnotations = x.annotations;
        wsf.audioUrl = audioUrl;
        wsf.elementId = elementId;

        wsf.setOptions(buildOptions(settings));
        setVisualization(settings.visualization);
        container.style.backgroundColor = settings.backgroundColor || '';

        // load the audio, or an empty waveform if there is no audio
        var loading = audioUrl ? wsf.load(audioUrl) : wsf.load('', [[0, 0]], 1);
        if (loading && loading.catch) {
          loading.catch(function(err) { console.error('wavesurfer: ', err); });
        }

        // apply the api queue (functions piped to the widget in R)
        (x.api || []).forEach(function(call) {
          try {
            widget[call.method](call);
          } catch (err) {
            console.error('wavesurfer: ' + call.method + ' failed', err);
          }
        });
      },

      resize: function(width, height) {
        // wavesurfer.js redraws itself on resize
      },

      // regions ------------------------------------------------------------
      ws_regions: function(message) {
        var dragSelection = !message || message.dragSelection !== false;
        if (dragSelection && !disableDragSelection) {
          disableDragSelection = plugins.regions.enableDragSelection({color: DRAG_REGION_COLOR});
        } else if (!dragSelection && disableDragSelection) {
          disableDragSelection();
          disableDragSelection = null;
        }
      },

      ws_add_regions: function(message) {
        whenReady(function() { insertAnnotations(message.annotations); });
      },

      ws_clear_regions: function() {
        whenReady(function() {
          plugins.regions.clearRegions();
          selectedRegion = null;
          syncRegions();
        });
      },

      // playback -----------------------------------------------------------
      ws_play: function(message) {
        whenReady(function() {
          var start = isNumber(message.start) ? message.start : undefined;
          var end = isNumber(message.end) ? message.end : undefined;
          wsf.play(start, end);
        });
      },

      ws_pause: function() {
        whenReady(function() { wsf.pause(); });
      },

      ws_play_pause: function() {
        whenReady(function() { wsf.playPause(); });
      },

      ws_stop: function() {
        whenReady(function() { wsf.stop(); });
      },

      ws_skip: function(message) {
        whenReady(function() {
          if (isNumber(message.offset)) wsf.skip(message.offset);
        });
      },

      ws_skip_backward: function(message) {
        whenReady(function() {
          var seconds = isNumber(message.seconds) ? message.seconds : settings.skipLength || 2;
          wsf.skip(-seconds);
        });
      },

      ws_skip_forward: function(message) {
        whenReady(function() {
          var seconds = isNumber(message.seconds) ? message.seconds : settings.skipLength || 2;
          wsf.skip(seconds);
        });
      },

      ws_seek_to: function(message) {
        whenReady(function() { wsf.seekTo(message.progress); });
      },

      ws_seek_and_center: function(message) {
        whenReady(function() {
          wsf.seekTo(message.progress);
          var wrapper = wsf.getWrapper();
          wsf.setScroll(Math.max(0, message.progress * wrapper.scrollWidth - wsf.getWidth() / 2));
        });
      },

      ws_set_mute: function(message) {
        whenReady(function() { wsf.setMuted(message.mute !== false); });
      },

      ws_toggle_mute: function() {
        whenReady(function() { wsf.setMuted(!wsf.getMuted()); });
      },

      ws_set_volume: function(message) {
        if (!isNumber(message.new_volume)) return;
        whenReady(function() { wsf.setVolume(Math.max(0, Math.min(1, message.new_volume))); });
      },

      ws_set_playback_rate: function(message) {
        if (!isNumber(message.rate)) return;
        whenReady(function() { wsf.setPlaybackRate(message.rate); });
      },

      // appearance ---------------------------------------------------------
      ws_set_wave_color: function(message) {
        wsf.setOptions({waveColor: message.color});
        send('_wave_color', message.color);
      },

      ws_set_progress_color: function(message) {
        wsf.setOptions({progressColor: message.color});
        send('_progress_color', message.color);
      },

      ws_set_cursor_color: function(message) {
        wsf.setOptions({cursorColor: message.color});
        send('_cursor_color', message.color);
      },

      ws_set_background_color: function(message) {
        container.style.backgroundColor = message.color || '';
        send('_background_color', message.color);
      },

      ws_set_height: function(message) {
        if (!isNumber(message.height)) return;
        WAVE_HEIGHT = message.height;
        if (settings.visualization !== 'spectrogram') {
          wsf.setOptions({height: message.height});
        } else if (plugins.mainSpectrogram) {
          plugins.mainSpectrogram.setOptions({height: message.height});
        }
      },

      ws_zoom: function(message) {
        if (!isNumber(message.px_per_sec)) return;
        whenReady(function() { wsf.zoom(message.px_per_sec); });
      },

      ws_toggle_interaction: function() {
        wsf.toggleInteraction(!wsf.options.interact);
      },

      // toggle between fitting the whole audio in the container and scrolling
      ws_toggle_scroll: function() {
        whenReady(function() {
          if (wsf.options.minPxPerSec > 0) {
            widget._minPxPerSec = wsf.options.minPxPerSec;
            wsf.zoom(0);
          } else {
            wsf.zoom(widget._minPxPerSec || settings.minPxPerSec || 50);
          }
        });
      },

      // loading ------------------------------------------------------------
      ws_load: function(message) {
        var peaks = message.peaks;
        if (peaks !== null && peaks !== undefined) {
          peaks = [].concat(peaks);
          if (!Array.isArray(peaks[0])) peaks = [peaks];
        } else {
          peaks = undefined;
        }
        audioUrl = message.url;
        wsf.audioUrl = audioUrl;
        initialAnnotations = null;
        var loading = wsf.load(message.url, peaks, isNumber(message.duration) ? message.duration : undefined);
        if (loading && loading.catch) {
          loading.catch(function(err) { console.error('wavesurfer: ', err); });
        }
      },

      ws_empty: function() {
        wsf.empty();
      },

      ws_destroy: function() {
        wsf.destroy();
      },

      // plugins ------------------------------------------------------------
      ws_minimap: function(message) {
        if (plugins.minimap) return;
        plugins.minimap = wsf.registerPlugin(WaveSurfer.Minimap.create(dropNulls({
          height: toPixels(message.height, 30),
          waveColor: message.waveColor,
          progressColor: message.progressColor
        })));
      },

      ws_destroy_minimap: function() {
        if (!plugins.minimap) return;
        wsf.unregisterPlugin(plugins.minimap);
        plugins.minimap = null;
      },

      ws_spectrogram: function(message) {
        if (plugins.spectrogram) return;
        plugins.spectrogram = wsf.registerPlugin(WaveSurfer.Spectrogram.create(dropNulls({
          fftSamples: isNumber(message.fftSamples) ? message.fftSamples : 512,
          labels: !!message.labels,
          height: toPixels(message.height, 128),
          colorMap: resolveColorMap(message.colorMap)
        })));
      },

      ws_destroy_spectrogram: function() {
        if (!plugins.spectrogram) return;
        wsf.unregisterPlugin(plugins.spectrogram);
        plugins.spectrogram = null;
      },

      ws_cursor: function(message) {
        if (plugins.hover) return;
        var style = message.customShowTimeStyle || {};
        var showTime = message.showTime !== false;
        var opts = dropNulls({
          lineColor: message.lineColor || wsf.options.cursorColor,
          lineWidth: isNumber(message.lineWidth) ? message.lineWidth : 1,
          labelColor: showTime ? (style.color || '#fff') : 'transparent',
          labelBackground: showTime ? (style['background-color'] || '#000') : 'transparent',
          labelSize: style['font-size'] || '10px'
        });
        if (isNumber(message.opacity) && message.opacity < 1 && /^#[0-9a-f]{3}([0-9a-f]{3})?$/i.test(opts.lineColor)) {
          // apply the opacity as the alpha channel of the line color
          var hex = opts.lineColor.slice(1);
          if (hex.length === 3) hex = hex.replace(/(.)/g, '$1$1');
          opts.lineColor = 'rgba(' + parseInt(hex.slice(0, 2), 16) + ',' + parseInt(hex.slice(2, 4), 16) + ',' +
            parseInt(hex.slice(4, 6), 16) + ',' + message.opacity + ')';
        }
        plugins.hover = wsf.registerPlugin(WaveSurfer.Hover.create(opts));
      },

      ws_destroy_cursor: function() {
        if (!plugins.hover) return;
        wsf.unregisterPlugin(plugins.hover);
        plugins.hover = null;
      },

      ws_timeline: function(message) {
        if (plugins.timeline) return;
        plugins.timeline = wsf.registerPlugin(WaveSurfer.Timeline.create());
      },

      ws_destroy_timeline: function() {
        if (!plugins.timeline) return;
        wsf.unregisterPlugin(plugins.timeline);
        plugins.timeline = null;
      },

      // microphone (record plugin) ------------------------------------------
      // The recording is passed back to Shiny as input$<id>_microphone: a list
      // with the base64 encoded WAV (16 kHz mono 16-bit PCM), its mime type,
      // size (bytes), duration (seconds), sample rate, number of channels,
      // bits per sample and a counter (see the 'wsRecording' input handler in R).
      // input$<id>_is_recording tells if the microphone is recording.
      ws_microphone: function(message) {
        if (plugins.record) return;
        var parameters = (message && message.parameters) || {};
        var record = wsf.registerPlugin(WaveSurfer.Record.create(parameters));
        var duration = 0;
        var counter = 0;
        record.on('record-start', function() {
          duration = 0;
          send('_is_recording', true);
        });
        record.on('record-progress', function(ms) {
          duration = ms / 1000;
        });
        record.on('record-end', function(blob) {
          send('_is_recording', false);
          record.stopMic();
          toWavPCM16(blob, RECORDING_SAMPLE_RATE).then(function(wav) {
            var reader = new FileReader();
            reader.onloadend = function() {
              // reader.result is a data URL: data:<mime>;base64,<data>
              var result = String(reader.result || '');
              counter += 1;
              send('_microphone:wsRecording', {
                data: result.substring(result.indexOf(',') + 1),
                type: wav.type,
                size: wav.size,
                duration: duration,
                sample_rate: RECORDING_SAMPLE_RATE,
                channels: 1,
                bits: 16,
                counter: counter
              });
            };
            reader.readAsDataURL(wav);
          }).catch(function(err) {
            console.error('wavesurfer: could not convert the recording to PCM', err);
          });
        });
        plugins.record = record;
      },

      ws_microphone_start: function(message) {
        if (!plugins.record) widget.ws_microphone({});
        if (plugins.record.isRecording()) return;
        // startRecording() also starts the microphone and its visualization
        plugins.record.startRecording().catch(function(err) {
          console.error('wavesurfer: could not start the microphone', err);
        });
      },

      ws_microphone_stop: function(message) {
        if (!plugins.record) return;
        // stopRecording() emits 'record-end' with the recorded audio, after
        // which the microphone is released
        if (plugins.record.isRecording() || plugins.record.isPaused()) {
          plugins.record.stopRecording();
        } else {
          plugins.record.stopMic();
        }
      },

      // events -------------------------------------------------------------
      ws_on: function(message) {
        var event = EVENT_ALIASES[message.event] || message.event;
        var handler = message.callback;
        if (typeof handler === 'string') {
          // callbacks sent with a Shiny message arrive as source code
          handler = new Function('return (' + handler + ');')();
        }
        if (typeof handler !== 'function') return;
        if (message.replace) widget.ws_un({event: event});
        var target = REGION_EVENTS.indexOf(event) >= 0 ? plugins.regions : wsf;
        target.on(event, handler);
        (userHandlers[event] = userHandlers[event] || []).push({target: target, handler: handler});
      },

      ws_un: function(message) {
        var event = EVENT_ALIASES[message.event] || message.event;
        (userHandlers[event] || []).forEach(function(h) { h.target.un(event, h.handler); });
        delete userHandlers[event];
      },

      ws_un_all: function() {
        Object.keys(userHandlers).forEach(function(event) { widget.ws_un({event: event}); });
      }
    };

    // attach the wsf object and the widget to the DOM
    container.wsf = wsf;
    container.widget = widget;

    return widget;
  }
});


if (HTMLWidgets.shinyMode) {
  var fxns = ['ws_add_regions', 'ws_clear_regions', 'ws_play', 'ws_pause',
              'ws_play_pause', 'ws_destroy', 'ws_empty',
              'ws_set_mute', 'ws_stop', 'ws_toggle_mute',
              'ws_toggle_interaction', 'ws_toggle_scroll',
              'ws_skip', 'ws_skip_backward', 'ws_skip_forward',
              'ws_set_wave_color', 'ws_set_progress_color', 'ws_set_volume',
              'ws_set_playback_rate', 'ws_set_background_color', 'ws_zoom',
              'ws_set_height', 'ws_load', 'ws_seek_to', 'ws_seek_and_center',
              'ws_minimap', 'ws_microphone', 'ws_regions',
              'ws_spectrogram', 'ws_cursor', 'ws_timeline',
              'ws_on', 'ws_un', 'ws_un_all', 'ws_microphone_stop', 'ws_microphone_start',
              'ws_set_cursor_color', 'ws_destroy_minimap',
              'ws_destroy_spectrogram', 'ws_destroy_cursor', 'ws_destroy_timeline'];

  fxns.forEach(function(fxn) {
    Shiny.addCustomMessageHandler("wavesurfer:" + fxn, function(message) {
      var el = document.getElementById(message.id);
      if (el && el.widget) {
        el.widget[fxn](message);
      }
    });
  });
}
