(() => {
  'use strict';
  const $ = id => document.getElementById(id);
  const lang = document.documentElement.lang;
  const rtl = lang === 'ar' || lang === 'ur';
  // Other languages are looked up by the English text, which is also the fallback.
  const say = (ar, english) => lang === 'ar' ? ar : window.playzoWords?.[english] ?? english;
  const kind = document.body.dataset.game;
  const accents = {
    twins: ['#284aa8', '#49efd2'],
    maze: ['#ef405d', '#ffc661'],
    glow: ['#6826de', '#ff70f3'],
    wire: ['#0f628c', '#8afa61'],
    basket: ['#c83570', '#ffbd45'],
    order: ['#2948df', '#2ee5fc'],
    pulse: ['#710bc0', '#fc69c6'],
    lanes: ['#156391', '#8b93ff'],
    spark: ['#dd4063', '#ff8755'],
    mirror: ['#2b5388', '#14dabb'],
    trail: ['#284aa8', '#49efd2'],
    reflex: ['#ef405d', '#ffc661'],
    catcher: ['#6826de', '#ff70f3'],
    slide: ['#0f628c', '#8afa61'],
    vault: ['#c83570', '#ffbd45'],
    slices: ['#2948df', '#2ee5fc'],
    balance: ['#710bc0', '#fc69c6'],
    shapes: ['#156391', '#8b93ff'],
    cups: ['#dd4063', '#ff8755'],
    words: ['#2b5388', '#14dabb'],
    quiz: ['#9957ff','#ffa6d6'], logic: ['#f4406d','#ffdb75'], math: ['#0096fe','#6ef8e0'],
    pattern: ['#7f65ff','#ffa0a1'], memory: ['#bc55ff','#71ecff'], odd: ['#03bbae','#b4f97a'],
    ink: ['#ff338b','#ffcf77']
  };
  const section = document.querySelector('section');
  const board = $('answers');
  const puzzle = $('puzzle');
  const meter = $('meter').firstElementChild;
  const int = n => Math.floor(Math.random()*n);
  const randomize = values => {
    const result = [...values];
    for (let i = result.length - 1; i > 0; --i) {
      const j = int(i+1);
      [result[i], result[j]] = [result[j], result[i]];
    }
    return result;
  };
  const send = (event, data={}) => {
    if (parent !== window) parent.postMessage({type:'playzo:'+event,...data}, '*');
  };
  document.documentElement.dir = rtl ? 'rtl' : 'ltr';
  document.body.style.setProperty('--accent', accents[kind][0]);
  document.body.style.setProperty('--second', accents[kind][1]);
  let round = 0, score = 0, chain = 0, best = 0, deadline = 0, timer;
  let active = false, busy = false, deck = [], ticket = 0, count;
  // Returns the tile the demo robot should press next, if there is one yet.
  let solve = null, demo = false;
  const later = (delay, callback) => {
    const at = ticket;
    setTimeout(() => { if (active && ticket === at) callback(); }, delay);
  };
  const button = (text, action) => {
    const node = document.createElement('button');
    node.textContent = text;
    node.onclick = () => action(node);
    board.append(node);
    return node;
  };
  function answer(chosen, correct, explanation) {
    if (!active || busy) return;
    if (performance.now() >= deadline) return finish();
    if (chosen !== correct) chosen.classList.add('wrong');
    correct.classList.add('correct');
    resolve(chosen === correct, explanation);
  }
  function resolve(success, explanation) {
    if (!active || busy) return;
    if (performance.now() >= deadline) return finish();
    busy = true;
    chain = success ? chain + 1 : 0;
    const gain = success ? 10 + Math.min(5, chain-1) : 0;
    score += gain;
    $('points').textContent = '★ ' + score;
    $('chain').textContent = say('تتابع ','Combo ') + chain + ' ×';
    section.classList.add(success ? 'won' : 'miss');
    for (const node of board.children) node.disabled = true;
    $('message').textContent = (success ? '✓ +' + gain : '✗') + '  ' + (explanation || say(success?'ممتاز!':'جرّب مرة أخرى',success?'Nice!':'Try again'));
    later(explanation ? 1250 : 650, next);
  };
  function options(values, index = 0, hint = '') {
    const nodes = values.map(label => button(label, chosen => answer(chosen,nodes[index],hint)));
    solve = () => nodes[index];
  }
  const numberOptions = correct => {
    const answers = randomize([correct,...randomize([1,-1,2,-2,3,4,5,9]).slice(0,3).map(d => d+correct)]);
    options(answers,answers.indexOf(correct));
  };
  function quiz() {
    const entry = deck.pop();
    $('question').textContent = say(entry[0],entry[1]);
    const values = entry.slice(2).map(v => say(...v.split('|').concat(v)));
    const shuffled = randomize(values);
    options(shuffled,shuffled.indexOf(values[0]),say('الإجابة ','Answer ') + values[0]);
  }
  function logic() {
    const fact = deck.pop();
    $('question').textContent = say(fact[0],fact[1]);
    options([say('صح','True'),say('خدعة','False')],fact[2]?0:1,say(fact[3],fact[4]));
  }
  function math() {
    $('question').textContent = say('كم الناتج؟','Solve the equation');
    const a = 4+int(6+round*3), b = 2+int(4+round);
    const [expr, result] = [
      [a+' + '+b, a+b], [a+b+' − '+b,a],
      [a+' × '+b, a*b], [a*b+' ÷ '+a,b]
    ][int(round<3 ? 2 : 4)];
    puzzle.textContent = expr+' = ?';
    numberOptions(result);
  }
  function pattern() {
    $('question').textContent = say('ما الرقم التالي؟','Which number comes next?');
    const d = int(round+3)+2, first = int(10)+2;
    const sequence = [
      i => first + i*d,
      i => first + (5-i)*d,
      i => first * 2**i,
      i => first + i*(i+1)/2
    ][int(round<3?2:4)];
    puzzle.textContent = [0,1,2,3].map(sequence).join(' · ')+' · ?';
    numberOptions(sequence(4));
  }
  function grid(n, action) {
    board.className = 'grid';
    board.style.setProperty('--n', n);
    return Array.from({length:n*n}, (_,i) => {
      const cell = button('', el => action(el,i));
      cell.setAttribute('aria-label',String(i+1));
      return cell;
    });
  }
  function odd() {
    $('question').textContent = say('أيّ سهم يختلف؟','Find the odd arrow');
    const size = 3+Math.floor(round/3), target = int(size*size);
    const cells = grid(size, chosen => answer(chosen,cells[target]));
    solve = () => cells[target];
    const angle = int(4)*90;
    cells.forEach((cell,i) => {
      const arrow = document.createElement('i');
      arrow.className = 'symbol';
      arrow.style.setProperty('--r',(angle+(i===target ? (round<5 ? 90 : 45) : 0))+'deg');
      cell.append(arrow);
    });
  }
  function memory() {
    $('question').textContent = say('احفظ الترتيب','Watch the sequence');
    const steps = Array.from({length:2+Math.floor(round/2)},()=>int(9));
    let cursor = 0;
    busy = true;
    const cells = grid(3,(chosen,index) => {
      if (busy) return;
      if (steps[cursor] !== index) return answer(chosen,cells[steps[cursor]]);
      chosen.classList.add('lit');
      later(160,()=>chosen.classList.remove('lit'));
      if (++cursor === steps.length) answer(chosen,chosen);
    });
    solve = () => cells[steps[cursor]];
    cells.forEach(c=>c.disabled=true);
    steps.forEach((index,i) => {
      later(i*570+240,()=>cells[index].classList.add('lit'));
      later(i*570+620,()=>cells[index].classList.remove('lit'));
    });
    later(steps.length*570+200,()=>{
      busy = false;
      $('question').textContent = say('كرّر الترتيب','Your turn');
      cells.forEach(c=>c.disabled=false);
    });
  }
  function ink() {
    $('question').textContent = say('اختر لون الحبر','Choose the ink color');
    const names = [say('أحمر','Red'),say('أخضر','Green'),say('أزرق','Blue'),say('أصفر','Yellow')];
    const color = int(4);
    puzzle.className = 'ink';
    puzzle.textContent = names[(color+1+int(3))%4];
    puzzle.style.color = ['#ff5361','#57ff7a','#5694ff','#ffde46'][color];
    const shuffled = randomize(names);
    options(shuffled,shuffled.indexOf(names[color]));
  }
  function reset() {
    ticket++;
    solve = null;
    board.replaceChildren();
    board.className = puzzle.className = '';
    puzzle.removeAttribute('style');
    board.removeAttribute('style');
    section.classList.remove('won', 'miss');
    puzzle.textContent = $('message').textContent = '';
  }
  function next() {
    if (round >= count) return finish();
    reset();
    busy = false;
    round++;
    $('step').textContent = say('الجولة ','Round ')+ '\u2066' +round+' / '+count+'\u2069';
    meter.style.width = (round/count*100)+'%';
    section.classList.remove('show');
    void section.offsetWidth;
    section.classList.add('show');
    const original = {quiz,logic,math,pattern,memory,odd,ink}[kind];
    if (original) return original();
    const mini = workshop[kind] || arcade[kind];
    const at = ticket;
    const live = () => active && !busy && at === ticket;
    mini({
      puzzle, board, round, int, randomize, say, lang, rtl, options, numberOptions,
      title: (ar, english) => { $('question').textContent = say(ar, english); },
      hint: text => { $('message').textContent = text; },
      done: (success, note) => { if(live()) resolve(success, note); },
      button: (text, fn) => button(text, node => { if(live()) fn(node); }),
      grid: (n, fn) => grid(n, (cell,i) => { if(live()) fn(cell,i); }),
      wait: (delay, fn) => later(delay, () => { if(live()) fn(); }),
      robot: fn => { solve = fn; },
      live
    });
  }
  function finish() {
    if (!active) return;
    active = false;
    clearInterval(timer);
    reset();
    $('step').textContent = 'PLAYZO ORIGINALS';
    $('question').textContent = say('نتيجتك ','Your score ') + score;
    $('message').textContent = score > best ? say('رقم شخصي جديد!','New personal best!') : '';
    best = Math.max(score,best);
    send('finish',{score});
    if (parent === window) intro();
  }
  function start(data) {
    if (active) return;
    active = true;
    demo = data.demo === true;
    best = Math.max(best,Number(data.progress?.best)||0);
    round = score = chain = 0;
    count = kind === 'memory' ? 7 : 10;
    deck = randomize(kind === 'quiz' ? quizBank : factBank);
    const seconds = data.challenge?.time_limit ? Math.max(2,data.challenge.time_limit-2) : (kind==='memory'||workshop[kind]||arcade[kind]?60:50);
    deadline = performance.now()+seconds*1000;
    $('points').textContent = '★ 0';
    $('chain').textContent = best ? say('الأفضل ','Best ')+best : '';
    const tick = () => {
      const left = Math.max(0,Math.ceil((deadline-performance.now())/1000));
      $('time').textContent = left+' s';
      if (!left) finish();
    };
    timer = setInterval(tick,160);
    tick();
    next();
    if (demo) robot();
  }

  // A labelled demo that plays by itself. It uses the same buttons as a player.
  function robot() {
    if (!active) return;
    const tile = busy ? null : solve?.();
    if (tile && !tile.disabled) {
      tile.classList.add('tap');
      setTimeout(() => tile.classList.remove('tap'),260);
      tile.click();
    }
    setTimeout(robot,{pulse:30,reflex:210,spark:480,lanes:240,catcher:240}[kind] || 750+int(750));
  }

  // Live watching sends the board's markup, so no screen recording is needed.
  const stage = document.querySelector('main');
  let lastFrame = '', queued = false;
  const frame = () => {
    queued = false;
    const html = stage.innerHTML;
    if (html === lastFrame || html.length > 16000) return;
    lastFrame = html;
    send('frame',{html,rtl});
  };
  const observer = new MutationObserver(() => {
    if (!queued) { queued = true; setTimeout(frame,90); }
  });
  function watch(on) {
    observer.disconnect();
    lastFrame = '';
    if (!on) return;
    observer.observe(stage,{subtree:true,childList:true,characterData:true,attributes:true});
    frame();
  }

  // Frames come from another player's device. Only inert layout markup is kept.
  const tags = new Set(['HEADER','FOOTER','SECTION','DIV','SPAN','SMALL','B','I','H1','BUTTON']);
  const attributes = new Set(['id','class','dir','style','disabled']);
  function mirror(data) {
    const page = new DOMParser().parseFromString(String(data.html).slice(0,16000),'text/html');
    for (const node of page.body.querySelectorAll('*')) {
      if (!tags.has(node.tagName)) { node.remove(); continue; }
      for (const {name,value} of [...node.attributes]) {
        if (!attributes.has(name) || (name === 'style' && /url|image|\\/i.test(value))) node.removeAttribute(name);
      }
    }
    stage.inert = true;
    document.documentElement.dir = data.rtl === true ? 'rtl' : 'ltr';
    stage.replaceChildren(...page.body.childNodes);
  }
  function intro() {
    board.className = 'solo';
    button(say('العب الآن','Play now'),()=>start({})).className = 'go';
  }
  window.addEventListener('message',e=>{
    if (e.source !== parent) return;
    if (e.data?.type === 'playzo:init') start(e.data);
    if (e.data?.type === 'playzo:watch') watch(e.data.on === true);
    if (e.data?.type === 'playzo:mirror') mirror(e.data);
  });
  let y;
  document.addEventListener('touchstart',e=>{y=e.touches[0]?.clientY},{passive:true});
  document.addEventListener('touchend',e=>{
    const delta = e.changedTouches[0]?.clientY-y;
    if (Math.abs(delta)>95) send('swipe',{direction:delta<0?1:-1});
  },{passive:true});
  if(parent === window) intro();
  else send('ready');
})();
