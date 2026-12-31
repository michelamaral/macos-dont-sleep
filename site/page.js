{
  const stage = document.getElementById('stage');
  const lid = document.getElementById('lid');
  const copy = document.getElementById('copy');
  const command = document.getElementById('command');
  const copyLabel = copy.textContent;
  let audio;
  let timers = [];
  let lines = [];
  let turn = 0;

  const chime = () => {
    const Audio = window.AudioContext || window.webkitAudioContext;
    if (!Audio) return;
    audio = audio || new Audio();
    audio.resume();
    [784, 1047, 1319, 1568, 2093].forEach((pitch, index) => {
      const start = audio.currentTime + 0.05 + index * 0.1;
      const tone = audio.createOscillator();
      const level = audio.createGain();
      tone.frequency.value = pitch;
      level.gain.setValueAtTime(0.0001, start);
      level.gain.exponentialRampToValueAtTime(0.16, start + 0.01);
      level.gain.exponentialRampToValueAtTime(0.0001, start + 0.5);
      tone.connect(level).connect(audio.destination);
      tone.start(start);
      tone.stop(start + 0.55);
    });
  };

  const loud = on => stage.classList.toggle('loud', on);

  const mime = () => {
    [0, 1100].forEach(start => {
      timers.push(setTimeout(loud, start, true), setTimeout(loud, start + 850, false));
    });
  };

  const shout = () => {
    if (!window.speechSynthesis) return mime();
    const current = turn;
    const voices = speechSynthesis.getVoices();
    const clown = voices.find(voice => voice.name.startsWith('Jester'));
    let heard = false;
    const giveUp = () => {
      if (heard || current !== turn) return;
      turn += 1;
      speechSynthesis.cancel();
      mime();
    };
    const silent = setTimeout(giveUp, 2000);
    timers.push(silent);
    lines = [1, 2].map(() => {
      const phrase = "Don't sleep!";
      const line = new SpeechSynthesisUtterance(phrase);
      let begin;
      const move = on => {
        clearTimeout(begin);
        if (current === turn) loud(on);
      };
      line.lang = 'en-US';
      line.voice = clown || voices.find(voice => voice.lang === 'en-US') || null;
      line.pitch = clown ? 1 : 1.8;
      line.onstart = () => {
        heard = true;
        clearTimeout(silent);
        begin = setTimeout(move, 350, true);
        timers.push(begin);
      };
      line.onboundary = event => move(event.charIndex < phrase.length - 1);
      line.onend = line.onerror = () => {
        move(false);
        giveUp();
      };
      return line;
    });
    lines.forEach(line => speechSynthesis.speak(line));
  };

  if (window.speechSynthesis) speechSynthesis.getVoices();

  lid.addEventListener('click', () => {
    const closed = stage.classList.toggle('closed');
    lid.setAttribute('aria-pressed', closed);
    lid.textContent = closed ? lid.dataset.open : lid.dataset.close;
    timers.forEach(clearTimeout);
    timers = [];
    turn += 1;
    loud(false);
    if (window.speechSynthesis) speechSynthesis.cancel();
    if (!closed) return;
    chime();
    timers.push(setTimeout(shout, 600));
  });

  copy.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(command.textContent);
      copy.textContent = copy.dataset.done;
    } catch {
      getSelection().selectAllChildren(command);
      copy.textContent = copy.dataset.fail;
    }
    setTimeout(() => { copy.textContent = copyLabel; }, 2500);
  });
}
