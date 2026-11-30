/* =========================================================
   自然音乐 · 在线播放器（真实感增强版）
   声音由 Web Audio API 在浏览器里实时合成：
   粉红 / 棕噪声分层底噪 + 缓慢起伏的滤波与音量 + 随机细节声
   （雨滴、水流气泡、鸟叫、虫鸣、柴火噼啪、风声）+ 轻混响与声像。
   不需要任何 mp3 资源，只依赖 detail.jsp 上的 #naturePlayer 容器。
   ========================================================= */
(function () {
    'use strict';

    var root = document.getElementById('naturePlayer');
    if (!root) { return; }

    var cover = root.getAttribute('data-cover') || 'forest';
    var tagName = root.getAttribute('data-tag') || '自然';
    var playlistTitle = root.getAttribute('data-title') || '自然歌单';

    var TRACKS = [
        { name: tagName + ' · 清晨片段', duration: 252, mood: 1.15 },
        { name: tagName + ' · 正午片段', duration: 398, mood: 1.25 },
        { name: tagName + ' · 黄昏片段', duration: 305, mood: 0.90 },
        { name: tagName + ' · 深夜片段', duration: 500, mood: 0.65 }
    ];

    /*
     * 四个时间段各有性格：清晨鸟鸣最密、正午蝉声最盛、黄昏虫蛙渐起、
     * 深夜则以蟋蟀蛙鸣和夜鸟为主。gap 为 0 的声源在该时段不会出现。
     */
    var SEGMENTS = [
        { bird: [1500, 4200], birdGap: [1100, 3000], gullGap: [3500, 8000],
          cicadaGap: [14000, 22000], cricketGap: [0, 0], frogGap: [0, 0],
          owlGap: [0, 0], nightBirdGap: [0, 0], padGap: [6000, 9500],
          bed: 0.85, bright: 1.12, padLevel: 0.9 },
        { bird: [1900, 4600], birdGap: [800, 2200], gullGap: [2200, 5500],
          cicadaGap: [2200, 5500], cricketGap: [7000, 14000], frogGap: [0, 0],
          owlGap: [0, 0], nightBirdGap: [0, 0], padGap: [7500, 11000],
          bed: 1.0, bright: 1.2, padLevel: 0.8 },
        { bird: [1100, 2800], birdGap: [3600, 8500], gullGap: [7000, 15000],
          cicadaGap: [6000, 12000], cricketGap: [1400, 3500], frogGap: [2600, 6000],
          owlGap: [22000, 45000], nightBirdGap: [9000, 18000], padGap: [5500, 8500],
          bed: 0.95, bright: 0.92, padLevel: 1.1 },
        { bird: [0, 0], birdGap: [0, 0], gullGap: [0, 0],
          cicadaGap: [10000, 20000], cricketGap: [500, 1500], frogGap: [900, 2600],
          owlGap: [11000, 28000], nightBirdGap: [6000, 14000], padGap: [8000, 12000],
          bed: 0.8, bright: 0.72, padLevel: 1.25 }
    ];

    var IDS = ['npPlay', 'npPrev', 'npNext', 'npIconPlay', 'npIconPause', 'npTitle',
               'npSub', 'npSeek', 'npCurrent', 'npDuration', 'npVolume', 'npTracks'];
    var els = {};
    IDS.forEach(function (id) { els[id] = document.getElementById(id); });
    if (!els.npPlay || !els.npTracks) { return; }

    var ctx = null;
    var master = null;
    var reverbSend = null;
    var noiseCache = {};
    var layers = [];
    var voices = [];
    var timers = [];
    var ticker = null;
    var playing = false;
    var session = 0;
    var index = 0;
    var elapsed = 0;

    function fmt(sec) {
        sec = Math.max(0, Math.floor(sec));
        var m = Math.floor(sec / 60);
        var s = sec % 60;
        return (m < 10 ? '0' + m : m) + ':' + (s < 10 ? '0' + s : s);
    }

    function rand(a, b) { return a + Math.random() * (b - a); }
    function panRandom() { return rand(-0.75, 0.75); }
    function seg() { return SEGMENTS[index]; }
    /* gap 为 0 表示当前时段不出场 */
    function every(gap, fn) {
        if (!gap || gap[1] <= 0) { return; }
        schedule(fn, gap[0], gap[1]);
    }

    function buildList() {
        els.npTracks.innerHTML = '';
        TRACKS.forEach(function (t, i) {
            var row = document.createElement('button');
            row.type = 'button';
            row.className = 'track track-btn';
            row.setAttribute('data-index', i);

            var no = document.createElement('span');
            no.className = 'no';
            no.textContent = ('0' + (i + 1)).slice(-2);

            var name = document.createElement('span');
            name.className = 'name';
            name.textContent = t.name;

            var len = document.createElement('span');
            len.className = 'len';
            len.textContent = fmt(t.duration);

            row.appendChild(no);
            row.appendChild(name);
            row.appendChild(len);
            row.addEventListener('click', function () { switchTo(i, true); });
            els.npTracks.appendChild(row);
        });
    }

    function renderTime() {
        var duration = TRACKS[index].duration;
        els.npCurrent.textContent = fmt(elapsed);
        els.npSeek.value = Math.min(100, Math.round(elapsed / duration * 100));
    }

    function render() {
        var t = TRACKS[index];
        els.npTitle.textContent = t.name;
        els.npDuration.textContent = fmt(t.duration);
        var rows = els.npTracks.children;
        for (var i = 0; i < rows.length; i++) {
            rows[i].className = 'track track-btn' + (i === index ? ' on' : '');
            if (i === index) {
                rows[i].setAttribute('aria-current', 'true');
            } else {
                rows[i].removeAttribute('aria-current');
            }
        }
        renderTime();
    }

    /* ---------- 音频基础 ---------- */

    function makeNoise(kind) {
        if (noiseCache[kind]) { return noiseCache[kind]; }
        var len = Math.floor(ctx.sampleRate * 6);
        var buf = ctx.createBuffer(1, len, ctx.sampleRate);
        var d = buf.getChannelData(0);
        var i, w;
        if (kind === 'brown') {
            var last = 0;
            for (i = 0; i < len; i++) {
                w = Math.random() * 2 - 1;
                last = (last + 0.02 * w) / 1.02;
                d[i] = Math.max(-1, Math.min(1, last * 3.5));
            }
        } else if (kind === 'pink') {
            var b0 = 0, b1 = 0, b2 = 0, b3 = 0, b4 = 0, b5 = 0, b6 = 0;
            for (i = 0; i < len; i++) {
                w = Math.random() * 2 - 1;
                b0 = 0.99886 * b0 + w * 0.0555179;
                b1 = 0.99332 * b1 + w * 0.0750759;
                b2 = 0.96900 * b2 + w * 0.1538520;
                b3 = 0.86650 * b3 + w * 0.3104856;
                b4 = 0.55000 * b4 + w * 0.5329522;
                b5 = -0.7616 * b5 - w * 0.0168980;
                d[i] = Math.max(-1, Math.min(1, (b0 + b1 + b2 + b3 + b4 + b5 + b6 + w * 0.5362) * 0.11));
                b6 = w * 0.115926;
            }
        } else {
            for (i = 0; i < len; i++) { d[i] = Math.random() * 2 - 1; }
        }
        noiseCache[kind] = buf;
        return buf;
    }

    function noiseSource(kind) {
        var s = ctx.createBufferSource();
        s.buffer = makeNoise(kind || 'pink');
        s.loop = true;
        s.playbackRate.value = rand(0.85, 1.15);
        return s;
    }

    function connectOut(node, pan, wet) {
        if (pan !== undefined && ctx.createStereoPanner) {
            var p = ctx.createStereoPanner();
            p.pan.value = pan;
            node.connect(p);
            p.connect(master);
            if (wet && reverbSend) { p.connect(reverbSend); }
            layers.push(p);
        } else {
            node.connect(master);
            if (wet && reverbSend) { node.connect(reverbSend); }
        }
    }

    function envelope(g, t, peak, attack, decay) {
        g.gain.setValueAtTime(0.0001, t);
        g.gain.exponentialRampToValueAtTime(Math.max(0.0002, peak), t + attack);
        g.gain.exponentialRampToValueAtTime(0.0001, t + attack + decay);
    }

    function voice(node, stopAt) {
        voices.push(node);
        node.onended = function () {
            var i = voices.indexOf(node);
            if (i >= 0) { voices.splice(i, 1); }
        };
        node.stop(stopAt);
    }

    /* 持续底噪层：噪声 -> 滤波 -> 音量 -> 声像/混响，可选 LFO 起伏 */
    function ambient(opt) {
        var src = noiseSource(opt.noise);
        var filter = ctx.createBiquadFilter();
        filter.type = opt.filter || 'lowpass';
        filter.frequency.value = opt.freq;
        filter.Q.value = opt.q === undefined ? 0.7 : opt.q;

        var gain = ctx.createGain();
        gain.gain.value = opt.level;

        src.connect(filter);
        filter.connect(gain);
        connectOut(gain, opt.pan, opt.wet);
        src.start();
        layers.push(src, filter, gain);

        if (opt.mod) {
            var lfo = ctx.createOscillator();
            lfo.frequency.value = opt.mod.rate;
            var amt = ctx.createGain();
            amt.gain.value = opt.mod.depth;
            lfo.connect(amt);
            amt.connect(opt.mod.target === 'freq' ? filter.frequency : gain.gain);
            lfo.start();
            layers.push(lfo, amt);
        }
        return gain;
    }

    /* 随机事件调度：切换/暂停时通过 session 与 timers 统一清理 */
    function schedule(fn, minMs, maxMs) {
        var id = session;
        var handle = null;
        function next() { return minMs + Math.random() * (maxMs - minMs); }
        function run() {
            if (!playing || id !== session) { return; }
            fn();
            handle = setTimeout(run, next());
        }
        handle = setTimeout(run, next() * 0.6);
        timers.push(function () { clearTimeout(handle); });
    }

    /* 短促噪声：雨滴 / 柴火噼啪 / 浪花 */
    function burst(opt) {
        var t = ctx.currentTime;
        var src = noiseSource(opt.noise || 'white');
        var f = ctx.createBiquadFilter();
        f.type = opt.filter || 'bandpass';
        f.frequency.value = opt.freq;
        f.Q.value = opt.q === undefined ? 1 : opt.q;
        var g = ctx.createGain();
        envelope(g, t, opt.peak, opt.attack || 0.002, opt.decay);
        src.connect(f);
        f.connect(g);
        connectOut(g, opt.pan === undefined ? panRandom() : opt.pan, opt.wet);
        src.start(t);
        voice(src, t + (opt.attack || 0.002) + opt.decay + 0.03);
    }

    /* 单音：鸟鸣的一个音符 / 气泡 / 猫头鹰 / 风的哨音 */
    function tone(opt) {
        var t = opt.at === undefined ? ctx.currentTime : opt.at;
        var o = ctx.createOscillator();
        o.type = opt.type || 'sine';
        var f = opt.freq;
        o.frequency.setValueAtTime(f * (opt.glideFrom || 0.94), t);
        o.frequency.exponentialRampToValueAtTime(f * (opt.glideTo || 1), t + opt.attack);
        o.frequency.exponentialRampToValueAtTime(f * (opt.tail || 0.96), t + opt.attack + opt.decay);
        var g = ctx.createGain();
        envelope(g, t, opt.peak, opt.attack, opt.decay);
        o.connect(g);
        connectOut(g, opt.pan === undefined ? panRandom() : opt.pan, opt.wet);
        o.start(t);
        voice(o, t + opt.attack + opt.decay + 0.05);
    }

    /* ---------- 各种自然细节声 ---------- */

    function bird() {
        var t = ctx.currentTime;
        var range = seg().bird;
        var base = rand(range[0], range[1]);
        var notes = 2 + Math.floor(Math.random() * 4);
        var trill = Math.random() < 0.35;
        var pan = panRandom();
        var distant = Math.random() < 0.3;
        for (var i = 0; i < notes; i++) {
            var at = t + i * (trill ? rand(0.06, 0.09) : rand(0.12, 0.24));
            var f = base * rand(0.92, 1.12);
            var dur = trill ? rand(0.05, 0.08) : rand(0.09, 0.18);
            tone({ at: at, freq: f, attack: 0.012, decay: dur,
                   peak: distant ? 0.012 : 0.028, pan: pan, wet: true,
                   glideFrom: 0.9, glideTo: 1.06, tail: 0.92 });
            if (!distant && Math.random() < 0.5) {
                tone({ at: at, freq: f * 2, attack: 0.01, decay: dur * 0.7,
                       peak: 0.007, pan: pan, wet: true, glideFrom: 0.94, glideTo: 1 });
            }
        }
    }

    function cricket() {
        var t = ctx.currentTime;
        var f = rand(3800, 5200);
        var pulses = 3 + Math.floor(Math.random() * 4);
        var pan = panRandom();
        var distant = Math.random() < 0.4;
        for (var i = 0; i < pulses; i++) {
            var at = t + i * rand(0.07, 0.1);
            tone({ at: at, freq: f, attack: 0.005, decay: 0.032,
                   peak: distant ? 0.006 : 0.015, pan: pan, wet: true,
                   glideFrom: 0.99, glideTo: 1, tail: 0.995 });
        }
    }

    function owl() {
        var t = ctx.currentTime;
        var pan = panRandom();
        for (var i = 0; i < 2; i++) {
            tone({ at: t + i * 0.62, freq: rand(310, 370), attack: 0.06, decay: 0.32,
                   peak: 0.018, pan: pan, wet: true, glideFrom: 1.04, glideTo: 1, tail: 0.88 });
        }
    }

    /* 海鸥：先上扬后下落的叫声，常连续两三声，带一点沙哑感 */
    function gull() {
        var t = ctx.currentTime;
        var pan = panRandom();
        var distant = Math.random() < 0.45;
        var notes = 2 + Math.floor(Math.random() * 3);
        for (var i = 0; i < notes; i++) {
            var at = t + i * rand(0.26, 0.42);
            var f = rand(850, 1450);
            var o = ctx.createOscillator();
            o.type = 'sawtooth';
            o.frequency.setValueAtTime(f * 0.78, at);
            o.frequency.exponentialRampToValueAtTime(f * 1.32, at + 0.07);
            o.frequency.exponentialRampToValueAtTime(f * 0.66, at + 0.3);
            var lp = ctx.createBiquadFilter();
            lp.type = 'lowpass';
            lp.frequency.value = rand(2100, 3200);
            var g = ctx.createGain();
            envelope(g, at, distant ? 0.007 : 0.018, 0.045, 0.28);
            o.connect(lp);
            lp.connect(g);
            connectOut(g, pan, true);
            o.start(at);
            voice(o, at + 0.38);
        }
    }

    /* 蝉鸣：高频宽带振翅声，用快速幅度调制做出连绵的"知了"质感 */
    function cicada() {
        var t = ctx.currentTime;
        var dur = rand(0.9, 2.4);
        var src = noiseSource('white');
        var bp = ctx.createBiquadFilter();
        bp.type = 'bandpass';
        bp.frequency.value = rand(4300, 6300);
        bp.Q.value = rand(4, 9);
        var buzz = ctx.createGain();
        buzz.gain.value = 0.6;
        var lfo = ctx.createOscillator();
        lfo.frequency.value = rand(28, 58);
        var amt = ctx.createGain();
        amt.gain.value = 0.4;
        lfo.connect(amt);
        amt.connect(buzz.gain);
        var g = ctx.createGain();
        envelope(g, t, rand(0.012, 0.026), 0.22, dur);
        src.connect(bp);
        bp.connect(buzz);
        buzz.connect(g);
        connectOut(g, panRandom(), true);
        src.start(t);
        lfo.start(t);
        voice(src, t + dur + 0.3);
        voice(lfo, t + dur + 0.3);
    }

    /* 蛙叫：低沉的"呱"，由几下短促的脉冲组成 */
    function frog() {
        var t = ctx.currentTime;
        var pan = panRandom();
        var f = rand(170, 320);
        var pulses = 3 + Math.floor(Math.random() * 3);
        for (var i = 0; i < pulses; i++) {
            var at = t + i * rand(0.11, 0.17);
            var o = ctx.createOscillator();
            o.type = 'sawtooth';
            o.frequency.setValueAtTime(f * 1.08, at);
            o.frequency.exponentialRampToValueAtTime(f * 0.82, at + 0.09);
            var lp = ctx.createBiquadFilter();
            lp.type = 'lowpass';
            lp.frequency.value = rand(700, 1300);
            var g = ctx.createGain();
            envelope(g, at, rand(0.018, 0.038), 0.012, 0.075);
            o.connect(lp);
            lp.connect(g);
            connectOut(g, pan, true);
            o.start(at);
            voice(o, at + 0.12);
        }
    }

    /* 夜鸟：比白天鸟鸣更低更柔的长音，带空旷感 */
    function nightBird() {
        var t = ctx.currentTime;
        var pan = panRandom();
        var notes = 1 + Math.floor(Math.random() * 2);
        for (var i = 0; i < notes; i++) {
            tone({ at: t + i * rand(0.5, 0.9), freq: rand(1150, 1950),
                   attack: 0.08, decay: rand(0.32, 0.55), peak: 0.011,
                   pan: pan, wet: true, glideFrom: 0.95, glideTo: 1.04, tail: 0.88 });
        }
    }

    function raindrop() {
        burst({ noise: 'white', filter: 'bandpass', freq: rand(1100, 3800),
                q: rand(5, 12), peak: rand(0.018, 0.055), decay: rand(0.02, 0.06), wet: false });
    }

    function bubble() {
        var f = rand(350, 1100);
        tone({ freq: f, attack: 0.005, decay: rand(0.04, 0.1),
               peak: rand(0.008, 0.022), pan: panRandom(), wet: false,
               glideFrom: 0.7, glideTo: 1.7, tail: 1.7 });
    }

    function crackle() {
        burst({ noise: 'white', filter: 'highpass', freq: rand(900, 4200),
                q: 0.7, peak: rand(0.03, 0.13), attack: 0.001,
                decay: rand(0.008, 0.05), wet: true });
        if (Math.random() < 0.12) {
            tone({ freq: rand(70, 130), attack: 0.004, decay: 0.07,
                   peak: 0.02, pan: panRandom(), wet: true, glideFrom: 1, glideTo: 1, tail: 0.7 });
        }
    }

    function windWhistle() {
        tone({ freq: rand(600, 1300), attack: rand(0.25, 0.5), decay: rand(0.8, 1.6),
               peak: 0.012, pan: panRandom(), wet: true, type: 'triangle',
               glideFrom: 0.75, glideTo: 1.15, tail: 0.8 });
    }

    /* 音乐铺底：五声音阶，缓慢淡入淡出，音量和密度都压低，不抢环境声 */
    function pad(scale) {
        var t = ctx.currentTime;
        var factor = TRACKS[index].mood;
        var base = scale[Math.floor(Math.random() * scale.length)] * factor;
        var pan = panRandom();
        var lv = seg().padLevel;
        tone({ at: t, freq: base, attack: 1.1, decay: 4.2, peak: 0.022 * lv,
               pan: pan, wet: true, type: 'triangle', glideFrom: 1, glideTo: 1, tail: 1 });
        tone({ at: t, freq: base * 2, attack: 1.4, decay: 3.6, peak: 0.008 * lv,
               pan: pan, wet: true, type: 'sine', glideFrom: 1, glideTo: 1, tail: 1 });
    }

    /* ---------- 每种封面的声景分层 ---------- */

    function buildForest() {
        var s = seg(), b = s.bed, br = s.bright;
        ambient({ noise: 'pink', filter: 'bandpass', freq: 720 * br, q: 0.6, level: 0.085 * b,
                  pan: -0.1, mod: { rate: 0.09, depth: 0.03 * b, target: 'gain' } });
        ambient({ noise: 'white', filter: 'highpass', freq: 2600 * br, q: 0.6, level: 0.022 * b,
                  pan: 0.35, mod: { rate: 0.17, depth: 0.014, target: 'gain' } });
        ambient({ noise: 'brown', filter: 'lowpass', freq: 190 * br, q: 0.7, level: 0.035 * b, wet: true });
        every(s.birdGap, bird);
        every(s.cicadaGap, cicada);
        every(s.cricketGap, cricket);
        every(s.frogGap, frog);
        every(s.owlGap, owl);
        every(s.nightBirdGap, nightBird);
        every(s.padGap, function () { pad([261.63, 293.66, 329.63, 392.00]); });
    }

    function buildField() {
        var s = seg(), b = s.bed, br = s.bright;
        ambient({ noise: 'pink', filter: 'bandpass', freq: 900 * br, q: 0.5, level: 0.07 * b,
                  pan: -0.15, mod: { rate: 0.13, depth: 0.025 * b, target: 'gain' } });
        ambient({ noise: 'white', filter: 'bandpass', freq: 3200 * br, q: 0.8, level: 0.018 * b,
                  pan: 0.4, mod: { rate: 0.21, depth: 0.012, target: 'gain' } });
        ambient({ noise: 'brown', filter: 'lowpass', freq: 220 * br, level: 0.03 * b, wet: true });
        every(s.birdGap, bird);
        every(s.cicadaGap, cicada);
        every(s.cricketGap, cricket);
        every(s.frogGap, frog);
        every(s.nightBirdGap, nightBird);
        every(s.padGap, function () { pad([293.66, 349.23, 440.00]); });
    }

    function buildRain() {
        var s = seg(), b = s.bed;
        ambient({ noise: 'white', filter: 'lowpass', freq: 5200 * s.bright, q: 0.5, level: 0.14 * b });
        ambient({ noise: 'pink', filter: 'highpass', freq: 900, q: 0.5, level: 0.055 * b,
                  mod: { rate: 0.11, depth: 0.02, target: 'gain' } });
        ambient({ noise: 'brown', filter: 'lowpass', freq: 260, level: 0.075 * b, wet: true });
        var drops = index === 1 ? [60, 170] : index === 0 ? [110, 280]
                  : index === 2 ? [90, 240] : [140, 340];
        schedule(raindrop, drops[0], drops[1]);
        every(s.padGap, function () { pad([220.00, 261.63, 329.63]); });
    }

    function buildOcean() {
        var s = seg(), b = s.bed;
        var swell = ambient({ noise: 'brown', filter: 'lowpass', freq: 520 * s.bright, q: 0.5,
                              level: 0.19 * b, wet: true,
                              mod: { rate: 0.085, depth: 0.09 * b, target: 'gain' } });
        var foam = ambient({ noise: 'white', filter: 'highpass', freq: 1600 * s.bright, q: 0.6,
                             level: 0.035 * b, pan: 0.15, wet: true,
                             mod: { rate: 0.085, depth: 0.028 * b, target: 'gain' } });
        ambient({ noise: 'brown', filter: 'lowpass', freq: 150, level: 0.05 * b });
        schedule(function () {
            var v = ctx.currentTime;
            swell.gain.setTargetAtTime(rand(0.13, 0.23) * b, v, 1.2);
            foam.gain.setTargetAtTime(rand(0.02, 0.05) * b, v, 1.2);
        }, 4000, 8000);
        schedule(function () {
            burst({ noise: 'white', filter: 'bandpass', freq: rand(700, 1800), q: 1.2,
                    peak: rand(0.015, 0.04), attack: 0.08, decay: rand(0.5, 1.2),
                    pan: panRandom(), wet: true });
        }, 2500, 6000);
        every(s.gullGap, gull);
        every(s.nightBirdGap, nightBird);
        every(s.padGap, function () { pad([196.00, 246.94, 293.66]); });
    }

    function buildStream() {
        var s = seg(), b = s.bed, br = s.bright;
        ambient({ noise: 'pink', filter: 'bandpass', freq: 1500 * br, q: 0.8, level: 0.14 * b,
                  pan: -0.1, mod: { rate: 0.19, depth: 0.035 * b, target: 'gain' } });
        ambient({ noise: 'brown', filter: 'lowpass', freq: 330 * br, level: 0.075 * b, wet: true });
        ambient({ noise: 'white', filter: 'highpass', freq: 3600 * br, q: 0.6, level: 0.02 * b,
                  pan: 0.3, mod: { rate: 0.26, depth: 0.012, target: 'gain' } });
        schedule(bubble, 110, 300);
        schedule(function () {
            burst({ noise: 'pink', filter: 'bandpass', freq: rand(600, 1400), q: 2,
                    peak: 0.018, attack: 0.01, decay: 0.15, pan: panRandom(), wet: true });
        }, 900, 2600);
        every(s.birdGap, bird);
        every(s.cicadaGap, cicada);
        every(s.frogGap, frog);
        every(s.padGap, function () { pad([246.94, 293.66, 369.99]); });
    }

    function buildWind() {
        var s = seg(), b = s.bed, br = s.bright;
        var body = ambient({ noise: 'brown', filter: 'lowpass', freq: 420 * br, q: 0.6,
                             level: 0.18 * b, wet: true,
                             mod: { rate: 0.07, depth: 0.1 * b, target: 'gain' } });
        ambient({ noise: 'pink', filter: 'bandpass', freq: 780 * br, q: 1.1, level: 0.045 * b,
                  pan: 0.2, wet: true, mod: { rate: 0.11, depth: 0.03 * b, target: 'gain' } });
        ambient({ noise: 'white', filter: 'highpass', freq: 2400 * br, q: 0.5, level: 0.015 * b,
                  pan: -0.3, mod: { rate: 0.15, depth: 0.01, target: 'gain' } });
        schedule(function () {
            body.gain.setTargetAtTime(rand(0.1, 0.26) * b, ctx.currentTime, 1.4);
        }, 3500, 7500);
        var whistleGap = index === 1 ? [2600, 6500] : index === 3 ? [8000, 16000] : [4500, 11000];
        schedule(windWhistle, whistleGap[0], whistleGap[1]);
        every(s.owlGap, owl);
        every(s.padGap, function () { pad([220.00, 261.63, 311.13]); });
    }

    function buildFire() {
        var s = seg(), b = s.bed;
        ambient({ noise: 'brown', filter: 'lowpass', freq: 240, level: 0.1 * b, wet: true });
        ambient({ noise: 'pink', filter: 'bandpass', freq: 850, q: 0.6, level: 0.035 * b,
                  mod: { rate: 0.23, depth: 0.018, target: 'gain' } });
        schedule(crackle, 70, 320);
        every(s.birdGap, bird);
        every(s.cricketGap, cricket);
        every(s.frogGap, frog);
        every(s.owlGap, owl);
        every(s.padGap, function () { pad([196.00, 233.08, 293.66]); });
    }

    function buildNight() {
        var s = seg(), b = s.bed, br = s.bright;
        ambient({ noise: 'brown', filter: 'lowpass', freq: 190 * br, level: 0.07 * b, wet: true });
        ambient({ noise: 'pink', filter: 'bandpass', freq: 620 * br, q: 0.5, level: 0.03 * b,
                  mod: { rate: 0.06, depth: 0.012, target: 'gain' } });
        every(s.birdGap, bird);
        every(s.cicadaGap, cicada);
        every(s.cricketGap, cricket);
        every(s.frogGap, frog);
        every(s.owlGap, owl);
        every(s.nightBirdGap, nightBird);
        every(s.padGap, function () { pad([174.61, 220.00, 261.63]); });
    }

    var BUILDERS = {
        forest: buildForest, rain: buildRain, ocean: buildOcean, field: buildField,
        stream: buildStream, wind: buildWind, fire: buildFire, night: buildNight
    };

    function ensureContext() {
        if (ctx) { return true; }
        var AC = window.AudioContext || window.webkitAudioContext;
        if (!AC) {
            els.npSub.textContent = '当前浏览器不支持音频播放，请换用新版 Chrome / Edge / Firefox';
            return false;
        }
        ctx = new AC();
        master = ctx.createGain();
        master.gain.value = parseInt(els.npVolume.value, 10) / 100 * 0.9;
        master.connect(ctx.destination);

        // 用合成的脉冲响应做一点空间混响，让环境声不贴耳
        var len = Math.floor(ctx.sampleRate * 1.8);
        var ir = ctx.createBuffer(2, len, ctx.sampleRate);
        for (var ch = 0; ch < 2; ch++) {
            var d = ir.getChannelData(ch);
            for (var i = 0; i < len; i++) {
                d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / len, 2.8);
            }
        }
        var conv = ctx.createConvolver();
        conv.buffer = ir;
        reverbSend = ctx.createGain();
        reverbSend.gain.value = 0.3;
        reverbSend.connect(conv);
        conv.connect(master);
        return true;
    }

    function startLayer() {
        (BUILDERS[cover] || buildForest)();
    }

    function stopSound() {
        playing = false;
        session++;
        if (ticker) { clearInterval(ticker); ticker = null; }
        timers.forEach(function (cleanup) { try { cleanup(); } catch (e) { /* 已清理 */ } });
        timers = [];
        voices.forEach(function (node) {
            try { node.stop(); } catch (e) { /* 已停止 */ }
        });
        voices = [];
        layers.forEach(function (node) {
            try { if (typeof node.stop === 'function') { node.stop(); } } catch (e) { /* 已停止 */ }
            try { node.disconnect(); } catch (e) { /* 已断开 */ }
        });
        layers = [];
        if (ctx && ctx.state === 'running') { ctx.suspend(); }
        els.npIconPlay.style.display = '';
        els.npIconPause.style.display = 'none';
        els.npPlay.setAttribute('aria-label', '播放');
        els.npSub.textContent = '已暂停 · 点击播放继续';
    }

    function play() {
        if (!ensureContext()) { return; }
        if (ctx.state === 'suspended') { ctx.resume(); }
        playing = true;
        startLayer();
        ticker = setInterval(function () {
            if (!playing) { return; }
            elapsed++;
            if (elapsed >= TRACKS[index].duration) {
                switchTo(index + 1, true);
                return;
            }
            renderTime();
        }, 1000);
        els.npIconPlay.style.display = 'none';
        els.npIconPause.style.display = '';
        els.npPlay.setAttribute('aria-label', '暂停');
        var part = TRACKS[index].name.split(' · ')[1] || '';
        els.npSub.textContent = playlistTitle + ' · ' + part + '声景（实时合成）';
    }

    function switchTo(i, autoplay) {
        var shouldPlay = autoplay || playing;
        stopSound();
        index = (i + TRACKS.length) % TRACKS.length;
        elapsed = 0;
        render();
        if (shouldPlay) { play(); }
    }

    els.npPlay.addEventListener('click', function () {
        if (playing) { stopSound(); } else { play(); }
    });
    els.npPrev.addEventListener('click', function () { switchTo(index - 1, false); });
    els.npNext.addEventListener('click', function () { switchTo(index + 1, false); });

    els.npSeek.addEventListener('change', function () {
        elapsed = Math.round(TRACKS[index].duration * parseInt(els.npSeek.value, 10) / 100);
        renderTime();
    });

    els.npVolume.addEventListener('input', function () {
        var v = parseInt(els.npVolume.value, 10) / 100 * 0.9;
        if (master && ctx) { master.gain.setTargetAtTime(v, ctx.currentTime, 0.02); }
    });

    window.addEventListener('pagehide', stopSound);

    buildList();
    render();
})();
