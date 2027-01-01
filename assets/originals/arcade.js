// Time-based games use elapsed time. A late frame cannot revive an expired round.
const arcade = (() => {
  'use strict';
  const piece = (parent,className,text='') => {
    const node=document.createElement('div');
    node.className=className;node.textContent=text;parent.append(node);
    return node;
  };
  function animate(api, tick) {
    const start=performance.now();
    const run=now=>{
      if(api.live() && tick(now-start)!==false)requestAnimationFrame(run);
    };
    requestAnimationFrame(run);
  }

  function pulse(api) {
    const {title,puzzle,say,int,round,button,done,board}=api;
    title('أوقف المؤشر داخل الهدف','Stop inside the target');
    puzzle.className='track';
    const width=29-round*1.35;
    const left=12+int(75-width);
    const zone=piece(puzzle,'zone');
    zone.style.left=left+'%';zone.style.width=width+'%';
    const marker=piece(puzzle,'pointer');
    const duration=1340-round*55;
    let position=0;
    animate(api,t=>{
      position=50-47*Math.cos(t/duration*Math.PI);
      marker.style.left=position+'%';
    });
    board.className='solo';
    const stop=button(say('توقّف','Stop'),()=>done(position>=left&&position<=left+width));
    stop.classList.add('go');
    api.robot(()=>position>left+width*.3&&position<left+width*.7?stop:null);
  }

  function lanesGame(api,collect) {
    const {title,button,puzzle,board,int,done,round,say,hint,wait}=api;
    if(collect)title('حرّك السلة تحت الجوهرة','Get under the gem');
    else title('بدّل المسار لتتفادى الحاجز','Change lanes to dodge');
    const count=collect?4:3;
    puzzle.className='road'+(collect?' rain':'');
    const position=(piece,i)=>{piece.style.left=(i+.5)/count*100+'%';};
    let lane=1,passes=0,last=-1;
    const player=piece(puzzle,'vehicle',collect?'🧺':'🚀');
    position(player,lane);
    board.className='steer';
    board.style.setProperty('--n',count);
    for(let i=0;i<count;i++){
      const control=button(collect?'◆':'▲',()=>{
        lane=i;
        position(player,lane);
        for(const [j,node] of Array.from(board.children).entries())node.classList.toggle('near',j===i);
      });
      control.setAttribute('aria-label',say('المسار ','Lane ')+(i+1));
      control.classList.toggle('near',i===lane);
    }
    function drop(){
      let target=collect?int(count):lane;
      if(collect && target===last)target=(target+1+int(count-1))%count;
      last=target;
      const item=piece(puzzle,'falling',collect?'💎':'🚧');
      position(item,target);
      const goal=collect?target:(target+1)%count;
      api.robot(()=>(collect?lane!==target:lane===target)?board.children[goal]:null);
      const period=1260-round*49;
      hint(say('المس زر المسار · ','Tap a lane · ')+(passes+1)+' / 3');
      animate(api,ms=>{
        const progress=Math.min(1,ms/period);
        item.style.top=progress*78+'%';
        if(progress<1)return;
        const ok=collect?lane===target:lane!==target;
        if(!ok)done(false);
        else if(++passes===3)done(true);
        else {item.remove();wait(125,drop);}
        return false;
      });
    }
    drop();
  }

  function spark(api){
    const {grid,title,round,int,done,wait,hint,say}=api;
    title('المس النجمة المتحركة','Tap the moving star');
    let target=-1,hits=0,jumps=0;
    const cells=grid(round>6?4:3,(node,i)=>{
      if (i!==target) {node.classList.add('wrong');return done(false);}
      if(++hits===3)return done(true);
      jump();
    });
    function jump(){
      if(++jumps>6)return done(false);
      const ticket=jumps;
      if(target!==-1){cells[target].textContent='';cells[target].classList.remove('lit');}
      let next=int(cells.length);
      if(next===target)next=(target+1)%cells.length;
      target=next;
      const cell=cells[target];
      cell.classList.add('lit');cell.textContent='⭐';
      hint('★ '+hits+' / 3 · '+say('فرص ','Chances ')+(7-jumps));
      wait(1100-round*55,()=>{if(ticket===jumps)jump();});
    }
    api.robot(()=>cells[target]);
    jump();
  }

  function reflex({title,int,wait,round,button,board,say,done,robot}) {
    title('انتظر اللون الأخضر','Wait for green');
    board.className='solo';
    let start;
    const pad=button(say('انتظر…','Wait…'),()=>{
      if(!start)return done(false,say('ضغطت مبكرًا','Too soon'));
      const ms=Math.round(performance.now()-start);
      done(ms<=limit,ms+' ms');
    });
    const limit=1050-round*52;
    pad.className='signal';
    robot(()=>start?pad:null);
    wait(750+int(1550),()=>{
      pad.classList.add('go');
      pad.textContent=say('اضغط الآن','GO!');
      start=performance.now();
      wait(limit,()=>done(false,say('حاول أسرع','A little faster')));
    });
  }

  function cups({title,button,board,say,done,int,wait,round,robot}) {
    title('راقب مكان النجمة','Follow the star');
    board.className='cups';
    const goal=int(3);
    const slots=[0,1,2];
    const speed=650-round*26;
    let ready=false;
    const cups=slots.map(i=>{
      const cup=button(i===goal?'⭐':'',()=>{
        if(!ready)return;
        cups[goal].textContent='⭐';cups[goal].classList.add('correct');
        if(i!==goal)cups[i].classList.add('wrong');
        done(i===goal);
      });
      cup.style.left=i*34+'%';
      cup.style.transitionDuration=speed+'ms';
      return cup;
    });
    robot(()=>ready?cups[goal]:null);
    let last=-1,changes=0;
    function swap(){
      const a=last===0?1:last===1?0:int(2);
      last=a;
      const u=slots.indexOf(a),v=slots.indexOf(a+1);
      [slots[u],slots[v]]=[slots[v],slots[u]];
      cups[u].style.left=slots[u]*34+'%';cups[v].style.left=slots[v]*34+'%';
      cups[u].classList.add('lift');
      wait(speed+50,()=>{
        cups[u].classList.remove('lift');
        changes++;
        if(changes<2+Math.floor(round/3))wait(145,swap);
        else {
          ready=true;
          title('أين النجمة؟','Where is the star?');
          cups.forEach((node,i)=>{node.textContent='?';node.setAttribute('aria-label',String(slots[i]+1));});
        }
      });
    }
    wait(950,()=>{cups[goal].textContent='';wait(180,swap);});
  }

  return {pulse,lanes:api=>lanesGame(api,false),catcher:api=>lanesGame(api,true),spark,reflex,cups};
})();
