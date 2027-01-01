// Puzzle rounds have no network access. Each handler receives a short-lived round API.
const workshop = (() => {
  'use strict';
  const range = n => Array.from({length:n},(_,i)=>i);
  const row = (i,n) => Math.floor(i/n);
  const neighbors = (a,b,n) => Math.abs(row(a,n)-row(b,n))+Math.abs(a%n-b%n) === 1;
  function tiles(api, count, columns, tap) {
    api.board.className = 'tiles';
    api.board.style.setProperty('--n',columns);
    return range(count).map(i=>api.button('',node=>tap(node,i)));
  }

  function twins(api) {
    const {round,randomize,title,hint,say,wait,done} = api;
    title('اعثر على الأزواج','Match all pairs');
    const n = round<4 ? 2 : round<8 ? 3 : 4;
    const icons = randomize(['🌻','🚀','🥝','🐳','🍓','🪐','🧩','🍄','🎨','🏀']).slice(0,n);
    const deck = randomize([...icons,...icons]);
    let open = null, matched=0, moves=n*2+1, locked=false;
    const label = () => hint(say('المحاولات المتبقية ','Turns left ')+moves);
    const cards = tiles(api,2*n,n,(node,i)=>{
      if (locked || open===i || node.disabled) return;
      node.textContent = deck[i];
      node.classList.add('flip');
      if (open===null) { open=i; return; }
      const other = cards[open];
      moves--; label();
      if (deck[open]===deck[i]) {
        [node,other].forEach(tile=>{ tile.disabled=true;tile.classList.add('correct'); });
        matched++;
        open=null;
        if (matched===n) return done(true);
      } else {
        locked=true;
        wait(500,()=>{
          [node,other].forEach(tile=>{ tile.textContent='?';tile.classList.remove('flip'); });
          open=null;locked=false;
        });
      }
      if (!moves) done(false);
    });
    api.robot(()=>locked?null:cards.find((tile,i)=>!tile.disabled&&i!==open&&(open===null||deck[i]===deck[open])));
    cards.forEach(tile=>{tile.textContent='?';});
    label();
  }

  function maze({title,int,grid,round,done,say,hint,robot}) {
    title('المس مربّعًا مجاورًا للوصول للماسة','Step next door to reach the gem');
    const n=round<=4 ? 4:5;
    const end=n*n-1;
    let active=0,steps=3*n,at=0;
    const route=new Set([0]);
    while (at<end) {
      at += (at%n===n-1 || (row(at,n)<n-1 && int(2))) ? n : 1;
      route.add(at);
    }
    const trail=[...route];
    robot(()=>cells[trail[trail.indexOf(active)+1]]);
    const cells=grid(n,(cell,i)=>{
      if (!neighbors(active,i,n) || cell.disabled) return;
      cells[active].textContent='';
      active=i;steps--;
      paint();
      if(i===end || !steps)done(i===end);
    });
    cells.forEach((cell,i)=>{
      if (!route.has(i) && int(4)!==0) {
        cell.disabled=true;cell.classList.add('wall');
      }
    });
    function paint() {
      cells[end].textContent='💎';
      cells[active].textContent='🟢';
      cells.forEach((cell,i)=>cell.classList.toggle('near',!cell.disabled&&neighbors(active,i,n)));
      hint(say('خطوات متبقية ','Steps left ')+steps);
    }
    paint();
  }

  function glow({grid,round,randomize,title,hint,say,done,robot}) {
    title('أطفئ الأنوار كلها','Turn all the lights off');
    const cells=grid(3,(_,i)=>{
      flip(i);
      if (cleared()) return done(true);
      if (--moves===0) return done(false);
      label();
    });
    const flips=round<4?1:round<8?2:3;
    let moves=flips+2;
    const flip=i=>cells.forEach((node,j)=>{
      if (j===i || neighbors(i,j,3)) node.classList.toggle('lit');
    });
    const cleared=()=>cells.every(cell=>!cell.classList.contains('lit'));
    const label=()=>hint(say('كل ضغطة تقلب جيرانها · بقي ','Taps flip neighbors · remaining ')+moves);
    const pressed=randomize(range(9)).slice(0,flips);
    pressed.forEach(flip);
    robot(()=>cells[pressed.pop()]);
    label();
  }

  function wire({grid,title,int,round,done,hint,say,robot}) {
    title('أدر الأسلاك لتوصيل البرق','Rotate the wires to connect');
    // Entry on the left, exit on the right. The scrambled board always has a solution.
    const ways=[[0,1,4,3,6,7,8],[0,3,4,1,2,5,8],[0,1,2,5,4,3,6,7,8],[0,3,6,7,4,1,2,5,8]];
    const path=ways[int(ways.length)];
    const delta=[-3,1,3,-1];
    const straight=['┃','━','┃','━'], bend=['┗','┏','┓','┛'];
    const parts=range(9).map(i=>{
      const k=path.indexOf(i);
      if(k<0)return null;
      const entry=k?delta.indexOf(path[k-1]-i):3;
      const exit=k===path.length-1?1:delta.indexOf(path[k+1]-i);
      const type=(entry+2)%4===exit?straight:bend;
      const angle=type===straight?entry%2:((entry+1)%4===exit?entry:exit);
      return {angle,type};
    });
    const solved=parts.map(part=>part?.angle);
    robot(()=>cells[path.find(i=>parts[i].angle!==solved[i])]);
    let moves=round<6?15:19;
    const cells=grid(3,(_,i)=>{
      if(!parts[i])return;
      parts[i].angle=(parts[i].angle+1)%4;
      moves--;
      paint();
      if (cells[8].classList.contains('powered'))done(true);
      else if(moves===0)done(false);
    });
    cells[0].classList.add('entry');
    cells[8].classList.add('exit');
    function paint() {
      let connected=true;
      path.forEach((i,k)=>{
        const part=parts[i], tile=cells[i];
        tile.classList.add('pipe');
        tile.textContent=part.type[part.angle];
        const needed=k===path.length-1?1:delta.indexOf(path[k+1]-i);
        const incoming=k?delta.indexOf(path[k-1]-i):3;
        const ports=[part.angle,(part.angle+(part.type===straight?2:1))%4];
        connected=connected&&ports.includes(needed)&&ports.includes(incoming);
        tile.classList.toggle('powered',connected);
      });
      hint(say('من أعلى اليسار إلى أسفل اليمين · ','Top left to bottom right · ')+moves);
    }
    parts.forEach((part,i)=>{ if(!part){cells[i].disabled=true;cells[i].classList.add('wall');} });
    const first=int(path.length);
    for(let i=0;i<(round<4?2:3);i++){
      const part=parts[path[(first+i)%path.length]];
      part.angle=(part.angle+1)%4;
    }
    paint();
  }

  function basket(api){
    const {randomize,round,puzzle,title,done}=api;
    const values=randomize(range(14+round).map(i=>i+1)).slice(0,6);
    const chosen=values.slice(0,round>4?3:2);
    const goal=chosen.reduce((a,b)=>a+b,0);
    api.robot(()=>coins.find(tile=>!tile.disabled&&chosen.includes(Number(tile.textContent))));
    title('اجمع المبلغ بالضبط','Make the exact total');
    let total=0;
    const paint=()=>{puzzle.textContent=total+' / '+goal;};
    const coins=tiles(api,6,3,(tile)=>{
      tile.disabled=true;
      tile.classList.add('correct');
      total+=Number(tile.textContent);
      paint();
      if(total>=goal || !coins.some(t=>!t.disabled && total+Number(t.textContent)<=goal))done(total===goal);
    });
    randomize(values).forEach((value,i)=>{coins[i].textContent=value;coins[i].classList.add('coin');});
    paint();
  }

  function order(api){
    const {round,title,randomize,done}=api;
    title('من الأصغر إلى الأكبر','Smallest to largest');
    const size=round<4?4:round<8?6:9;
    const numbers=randomize(range(50).map(i=>i+1)).slice(0,size);
    const order=[...numbers].sort((a,b)=>a-b);
    const cells=tiles(api,size,size===4?2:3,(cell,i)=>{
      if(numbers[i]!==order[0]){
        cells[numbers.indexOf(order[0])].classList.add('correct');
        cell.classList.add('wrong');
        return done(false);
      }
      cell.classList.add('correct');cell.disabled=true;
      order.shift();
      if(!order.length)done(true);
    });
    cells.forEach((tile,i)=>{tile.textContent=numbers[i];});
    api.robot(()=>cells[numbers.indexOf(order[0])]);
  }

  function mirror({grid,title,int,round,done,robot}){
    title('حدّد صورة النقطة في المرآة','Tap the reflected dot');
    const n=round<5?4:6;
    const vertical=int(2)===1;
    const pos=int(n*n);
    const target=vertical?row(pos,n)*n+n-1-pos%n:(n-row(pos,n)-1)*n+pos%n;
    const cells=grid(n,(tile,i)=>{
      cells[target].classList.add('correct');
      if(i!==target)tile.classList.add('wrong');
      done(i===target);
    });
    robot(()=>cells[target]);
    cells[pos].classList.add('lit');
    cells.forEach((tile,i)=>{
      if ((vertical?i%n:row(i,n))===n/2-1)tile.classList.add(vertical?'right-line':'bottom-line');
    });
  }

  function trail({title,grid,randomize,int,round,done,wait,robot}){
    title('احفظ المسار من ١','Remember the path from 1');
    const path=[int(16)];
    while(path.length<3+Math.floor(round/3)){
      const next=randomize(range(16)).find(i=>!path.includes(i)&&neighbors(i,path[path.length-1],4));
      if(next==null)break;
      path.push(next);
    }
    let index=0,ready=false;
    robot(()=>ready?cells[path[index]]:null);
    const cells=grid(4,(tile,i)=>{
      if(!ready || tile.disabled)return;
      if(i!==path[index]){
        cells[path[index]].classList.add('correct');tile.classList.add('wrong');
        return done(false);
      }
      tile.classList.add('lit');tile.textContent=++index;tile.disabled=true;
      if(index===path.length)done(true);
    });
    path.forEach((i,j)=>{cells[i].classList.add('lit');cells[i].textContent=j+1;});
    wait(1350+path.length*100,()=>{
      title('تتبّع المسار بالترتيب','Retrace the path');
      cells.forEach(tile=>{tile.classList.remove('lit');tile.textContent='';});
      ready=true;
    });
  }

  function slide({title,grid,round,randomize,done,say,hint,robot}){
    title('رتب من اليسار واترك الفراغ أخيرًا','Sort left to right, leave the gap last');
    const size=round<3?2:3, last=size*size-1;
    const pieces=range(last+1);
    let empty=last,previous=-1,moves=12+round;
    const undo=[];
    robot(()=>cells[undo.pop()]);
    const swap=i=>{
      pieces[empty]=pieces[i];pieces[i]=last;
      previous=empty;empty=i;
    };
    const solved=()=>pieces.every((v,i)=>v===i);
    for(let i=0;i<2+Math.floor(round/2);i++){
      undo.push(empty);
      swap(randomize(range(last+1)).find(j=>j!==previous&&neighbors(empty,j,size)));
    }
    if(solved()){undo.splice(0,undo.length,last);swap(last-1);}
    const cells=grid(size,(_,i)=>{
      if(!neighbors(empty,i,size))return;
      swap(i);moves--;paint();
      if(solved()||moves===0)done(solved());
    });
    function paint(){
      cells.forEach((tile,i)=>{
        tile.textContent=pieces[i]===last?'':pieces[i]+1;
        tile.classList.toggle('wall',i===empty);
        tile.classList.toggle('near',pieces[i]===i&&i!==empty);
      });
      hint(say('الحركات المتبقية ','Moves left ')+moves);
    }
    paint();
  }

  function vault(api) {
    const {title,round,randomize,puzzle,hint,say,done}=api;
    title('اكتشف ترتيب الرموز','Find the secret order');
    const count=round<4?3:4;
    const symbols=['⭐','💎','🍒','🌙','🥝'];
    const secret=randomize(symbols).slice(0,count);
    let guesses=0;
    const slots=secret.map(()=>null);
    const paint=()=>{puzzle.textContent=slots.map(s=>s||'◌').join(' ');};
    const buttons=tiles(api,5,5,(tile,i)=>{
      const k=slots.indexOf(null);
      if(k<0||tile.disabled)return;
      guesses++;
      if(symbols[i]===secret[k]){
        slots[k]=symbols[i];paint();
        buttons.forEach((t,j)=>{
          t.disabled=slots.includes(symbols[j]);
          t.classList.remove('wrong');
          t.classList.toggle('correct',t.disabled);
        });
        if(!slots.includes(null))return done(true);
      }else{
        tile.classList.add('wrong');tile.disabled=true;
      }
      if(guesses>=count*3)return done(false,secret.join(' '));
      label();
    });
    api.robot(()=>buttons[symbols.indexOf(secret[slots.indexOf(null)])]);
    function label(){hint(say('اختر الرمز التالي · محاولات ','Guess the next symbol · tries ')+(count*3-guesses));}
    buttons.forEach((tile,i)=>{tile.textContent=symbols[i];});
    label();paint();
  }

  function slices({title,int,button,done,board,robot}){
    title('أي حصة أكبر؟','Which fraction is larger?');
    const create=()=>{const d=3+int(8);return {d,n:1+int(d-1)};};
    const a=create();
    let b=create();
    while(a.n*b.d===b.n*a.d)b=create();
    const correct=a.n*b.d>b.n*a.d?0:1;
    board.dir='ltr';
    robot(()=>board.children[correct]);
    [a,b].forEach(({n,d},i)=>{
      const tile=button(n+' / '+d,node=>{
        board.children[correct].classList.add('correct');
        if(i!==correct)node.classList.add('wrong');
        done(i===correct);
      });
      const pie=document.createElement('div');
      pie.className='pie';
      pie.style.setProperty('--arc',n/d*360+'deg');
      pie.style.setProperty('--tick',360/d+'deg');
      tile.prepend(pie);
    });
  }

  function balance({title,puzzle,int,round,numberOptions}){
    title('ما وزن الشكل المجهول؟','How heavy is one triangle?');
    const a=2+int(6),b=1+int(5+round),n=round<5?2:3;
    const sum=b*n+a;
    puzzle.className='scale';
    puzzle.textContent='● = '+a+'\n'+'▲'.repeat(n)+' + ● = '+sum;
    numberOptions(b);
  }

  function shapes({title,say,puzzle,int,randomize,round,numberOptions}) {
    const icons=['🔵','🟢','🟧','🔷','🔺','⭐'];
    const symbol=icons[int(icons.length)],other=icons.filter(i=>i!==symbol);
    const n=2+int(round+3);
    const question=say('كم عدد # ؟','How many # can you see?').replace('#',symbol);
    title(question,question);
    const deck=randomize([...Array(n).fill(symbol),...range(15+round-n).map(()=>other[int(other.length)])]);
    puzzle.className='crowd';
    for(const icon of deck){
      const node=document.createElement('span');node.textContent=icon;
      puzzle.append(node);
    }
    numberOptions(n);
  }

  const dictionary=[
    ['قمر','moon','يدور حول الأرض','Orbits Earth'],
    ['قلم','pen','نكتب به','Writes with ink'],
    ['مفتاح','key','يفتح القفل','Opens a lock'],
    ['سحابة','cloud','تمطر من السماء','Holds rain'],
    ['قارب','boat','يطفو على النهر','Floats on a river'],
    ['ساعة','clock','تخبرنا بالوقت','Tells the time'],
    ['تفاح','apple','فاكهة حمراء أو خضراء','Red or green fruit'],
    ['ثلج','snow','يتساقط في الشتاء','Falls in winter'],
    ['شمس','sun','نجم يضيء نهارنا','Lights our day'],
    ['كتاب','book','له غلاف وصفحات','Has a cover and pages'],
    ['عسل','honey','يصنعه النحل','Made by bees'],
    ['حوت','whale','أكبر حيوان في البحر','Largest marine animal'],
    ['مطر','rain','قطرات من السماء','Drops from the sky'],
    ['كوكب','planet','يدور حول نجم','Orbits a star'],
    ['جبل','peak','قمّة عالية','Top of a mountain'],
    ['قلب','heart','يضخ الدم','Pumps blood'],
    ['سمكة','fish','تتنفس بالخياشيم','Breathes through gills'],
    ['أسد','lion','يزأر وله لبدة','Has a mane and roars'],
    ['خبز','bread','يُخبز من العجين','Baked from dough'],
    ['مرآة','mirror','تعكس صورتك','Shows your reflection']
  ];
  let wordDeck=[];
  function words(api){
    const {lang,rtl,title,randomize,round,done,puzzle,say,hint,robot}=api;
    if(round===1)wordDeck=randomize(dictionary);
    const [ar,eng,clue,englishClue]=wordDeck.pop();
    const word=say(ar,eng).toLocaleUpperCase(lang);
    // Hindi and Bengali letters can span several code points.
    const spelling=globalThis.Intl?.Segmenter?Array.from(new Intl.Segmenter(lang).segment(word),part=>part.segment):[...word];
    title(clue,englishClue);
    const letters=randomize(spelling);
    if(letters.join('')===word)letters.push(letters.shift());
    let result='',found=0,hearts=3;
    puzzle.dir=rtl?'rtl':'ltr';
    const label=()=>{
      puzzle.textContent=result+' ·'.repeat(letters.length-found);
      hint(say('رتّب الحروف ','Build the word ')+'♥'.repeat(hearts));
    };
    const cells=tiles(api,letters.length,Math.min(letters.length,4),(tile,i)=>{
      if(tile.disabled)return;
      if(spelling[found]===letters[i]){
        result+=letters[i];found++;
        tile.disabled=true;tile.classList.add('correct');
        if(result===word)return done(true,word);
      } else {
        tile.classList.add('wrong');
        api.wait(240,()=>tile.classList.remove('wrong'));
        if(!--hearts)return done(false,word);
      }
      label();
    });
    cells.forEach((tile,i)=>{tile.textContent=letters[i];});
    robot(()=>cells.find((tile,i)=>!tile.disabled&&letters[i]===spelling[found]));
    label();
  }

  return {twins,maze,glow,wire,basket,order,mirror,trail,slide,vault,slices,balance,shapes,words};
})();
