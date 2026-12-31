{
  const stage = document.getElementById('stage');
  const lid = document.getElementById('lid');
  const copy = document.getElementById('copy');
  const command = document.getElementById('command');
  const copyLabel = copy.textContent;
  let audio;
  let quiet;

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

  const shout = () => {
    if (!window.speechSynthesis) return;
    const voices = speechSynthesis.getVoices();
    const line = new SpeechSynthesisUtterance("Don't sleep! Don't sleep!");
    const clown = voices.find(voice => voice.name.startsWith('Jester'));
    line.lang = 'en-US';
    line.voice = clown || voices.find(voice => voice.lang === 'en-US') || null;
    line.pitch = clown ? 1 : 1.8;
    speechSynthesis.speak(line);
  };

  if (window.speechSynthesis) speechSynthesis.getVoices();

  lid.addEventListener('click', () => {
    const closed = stage.classList.toggle('closed');
    lid.setAttribute('aria-pressed', closed);
    lid.textContent = closed ? lid.dataset.open : lid.dataset.close;
    clearTimeout(quiet);
    stage.classList.toggle('loud', closed);
    if (window.speechSynthesis) speechSynthesis.cancel();
    if (!closed) return;
    chime();
    quiet = setTimeout(shout, 600);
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
