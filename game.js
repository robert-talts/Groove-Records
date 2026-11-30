{
const MONTH=60,END_M=240,KEY='grooveTycoon.v6';
const $=s=>document.querySelector(s);
const cv=$('#scr'),cx=cv.getContext('2d'),SC=3;cx.setTransform(SC,0,0,SC,0,0);cx.imageSmoothingEnabled=false;
/* Pixel art: pieces of BeeZeeBox's Cyberpunk City Exterior & Interiors tilesets (beezeebox.itch.io), combined into sprites.png */
const SPR={"char0":[0,0,64,64],"char1":[65,0,64,64],"char2":[130,0,64,64],"char3":[0,65,64,64],"char4":[65,65,64,64],"sHotel":[130,65,7,32],"a_red0":[138,65,16,32],"a_red1":[155,65,16,32],"a_red2":[172,65,16,32],"a_cy0":[189,65,16,32],"a_cy1":[206,65,16,32],"a_cy2":[223,65,16,32],"a_gr0":[240,65,16,32],"a_gr1":[0,130,16,32],"a_gr2":[17,130,16,32],"a_bl0":[34,130,16,32],"a_bl1":[51,130,16,32],"a_bl2":[68,130,16,32],"a_pk0":[85,130,16,32],"a_pk1":[102,130,16,32],"a_pk2":[119,130,16,32],"a_or0":[136,130,16,32],"a_or1":[153,130,16,32],"a_or2":[170,130,16,32],"sClub":[187,130,9,31],"sFood":[197,130,9,31],"sEat247":[207,130,32,31],"sInn":[240,130,12,28],"sEat":[0,163,10,28],"sBar":[11,163,10,28],"arcade1":[22,163,14,27],"fish0":[37,163,30,25],"fish1":[68,163,30,25],"fish2":[99,163,30,25],"fish3":[130,163,30,25],"fish4":[161,163,30,25],"fish5":[192,163,30,25],"vendR":[223,163,14,21],"vend1":[238,163,14,20],"vend2":[0,192,14,20],"vend3":[15,192,14,20],"vend4":[30,192,14,20],"benchO":[45,192,42,19],"trash1":[88,192,10,15],"signOpen":[99,192,29,12],"sMarket":[129,192,39,11],"sShopping":[169,192,47,11],"sMart":[217,192,27,10],"plant2":[245,192,7,9],"plant1":[0,213,5,8]};
const ATL=new Image();let atlOK=false;ATL.onload=()=>{atlOK=true};ATL.src='sprites.png?v=202611290854';
function spr(n,x,y){const q=SPR[n];if(!atlOK||!q)return false;cx.drawImage(ATL,q[0],q[1],q[2],q[3],Math.round(x),Math.round(y),q[2],q[3]);return true}
const sprW=n=>SPR[n]?SPR[n][2]:0;
function chr(i,row,fr,x,y){const q=SPR['char'+i];cx.drawImage(ATL,q[0]+fr*16,q[1]+row*16,16,16,Math.round(x)-8,Math.round(y)-16,16,16)}
function sprPerson(o,x,y){let row=0;const mv=o.moving;if(o.face!=null)row=o.face;else if(mv){const dx=(o.tx??o.x)-o.x,dy=(o.ty??o.y)-o.y;row=Math.abs(dx)>Math.abs(dy)?(dx<0?2:3):(dy<0?1:0)}
 const fr=mv?((o.walk*8|0)%4):0;Rf(x-4,y-T,8,1+T,'rgba(0,0,0,.32)');chr(o.spr,row,fr,x,y);if(o.me)swag(row,fr,Math.round(x)-8,Math.round(y)-16)}
const HEADT=[[0,1,0,1],[1,0,1,0],[1,0,1,0],[1,0,1,0]];
function swag(row,fr,ox,oy){const t=oy+HEADT[row][fr],C='#141414',G='#ffd24f',S='#0a0a12';if(st&&st.up.walkman&&music){const hp=st.hp||'#ff4fd8';if(row<2){Rf(ox+3,t+1,10,T,'#c8d0dc');R(ox+2,t+4,2,3,hp);R(ox+12,t+4,2,3,hp)}else{Rf(ox+5,t,6,T,'#c8d0dc');R(row==2?ox+8:ox+6,t+4,2,3,hp)}}
 if(row==0){R(ox+4,t+1,8,2,C);Rf(ox+3,t+3,10,T*2,C);Rf(ox+7.33,t+1.33,1.33,T,G);R(ox+4,t+6,3,2,S);R(ox+9,t+6,3,2,S);Rf(ox+7,t+6,2,T,S);Rf(ox+4+T,t+6+T,T,T,'#8fd8ff');Rf(ox+9+T,t+6+T,T,T,'#8fd8ff');Rf(ox+6,t+10,4,T,G);Rf(ox+7.67,t+10+T,T*2,T*2,G)}
 else if(row==1){R(ox+4,t+1,8,3,C);R(ox+7,t+3,2,1,'#3a3a3a');R(ox+4,t+4,8,3,'#8a5a36');Rf(ox+5,t+4+T,1,2,'#6a4026');Rf(ox+8,t+4+T,1,2,'#6a4026');Rf(ox+10,t+5,1,1,'#6a4026');R(ox+6,t+7,4,1,'#f1c27d');Rf(ox+5,t+8+T,6,T,G)}
 else if(row==2){R(ox+4,t+1,8,2,C);Rf(ox+1,t+3,7,T*2,C);R(ox+6,t+6,2,2,S);Rf(ox+8,t+6,3,T,S);Rf(ox+6+T,t+6+T,T,T,'#8fd8ff');Rf(ox+6,t+9+T,3,T,G)}
 else{R(ox+4,t+1,8,2,C);Rf(ox+8,t+3,7,T*2,C);R(ox+8,t+6,2,2,S);Rf(ox+5,t+6,3,T,S);Rf(ox+9,t+6+T,T,T,'#8fd8ff');Rf(ox+7,t+9+T,3,T,G)}}
const MON=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
const G=[
{id:'rock',n:'Synthwave',c:'#ff4fd8',hair:'visor',k:[[2070,1],[2080,.85],[2089,.75]]},
{id:'soul',n:'Chrome Funk',c:'#ffb24f',hair:'afro',k:[[2070,.9],[2076,.8],[2082,.5],[2089,.45]]},
{id:'country',n:'Colony Country',c:'#d8834a',hair:'hat',k:[[2070,.5],[2078,.5],[2080,.75],[2083,.5],[2089,.55]]},
{id:'jazz',n:'Quantum Jazz',c:'#5a8cff',hair:'dome',k:[[2070,.55],[2080,.35],[2089,.3]]},
{id:'reggae',n:'Lunar Dub',c:'#5dff9a',hair:'dread',from:2072,k:[[2072,.1],[2076,.5],[2081,.4],[2089,.2]],news:'Lunar Dub, with its slow low-gravity basslines, is drifting down from the Moon colonies.'},
{id:'disco',n:'Bot-Pop',c:'#ff6ab0',hair:'antennae',from:2074,k:[[2074,.15],[2076,.7],[2078,1.3],[2079.4,1.45],[2079.8,.4],[2081,.12],[2089,.1]],news:'Bot-Pop, music written entirely by AIs, is pouring out of the dance clubs.'},
{id:'punk',n:'Gridpunk',c:'#c6ff4f',hair:'mohawk',from:2076,k:[[2076,.2],[2077.5,.65],[2080,.45],[2089,.3]],news:'Gridpunk: hackers making loud, anti-corporate noise from the undercity.'},
{id:'newwave',n:'Holowave',c:'#4ff3ff',hair:'big',from:2078,k:[[2078,.2],[2080,.6],[2082.5,1.05],[2085,.7],[2089,.4]],news:'Holowave bands are performing as giant holograms. Kids love it.'},
{id:'metal',n:'Mech Metal',c:'#a8b4c8',hair:'horns',k:[[2070,.3],[2079,.45],[2083,.85],[2087,1.15],[2089,.95]]},
{id:'synth',n:'Orbital Ambient',c:'#b48cff',hair:'halo',from:2080,k:[[2080,.25],[2082,.7],[2084.5,.95],[2089,.4]],news:'Orbital Ambient, recorded in zero gravity, is the new sound of the stations.'},
{id:'hiphop',n:'Neuro-Rap',c:'#ff8a3d',hair:'cap',from:2079.6,k:[[2079.6,.1],[2082,.25],[2084,.45],[2087,.85],[2089,1.15]],news:'Neuro-Rap, beamed straight into your implants, is climbing the charts.'}];
const GI=Object.fromEntries(G.map(g=>[g.id,g]));
const F=[{id:'lp',n:'Retro vinyl',mult:1,k:[[2070,.8],[2075,.6],[2080,.5],[2085,.3],[2089,.08]]},
{id:'8t',n:'Data chip',mult:1,up:'rack8',k:[[2070,.15],[2075,.25],[2079,.12],[2082,.02],[2084,0]]},
{id:'cas',n:'Cassette tape',mult:1,up:'cass',k:[[2070,.05],[2075,.15],[2080,.38],[2085,.6],[2089,.52]]},
{id:'cd',n:'Neural plug-in',mult:1.75,up:'cdr',k:[[2082.9,0],[2084,.05],[2086,.17],[2088,.33],[2089,.4]]}];
const U=[
{id:'bins',n:'Extra crates',d:'+2 crate slots so you can carry more genres. Rent goes up a bit.',c:600,max:3,v:0},
{id:'stereo',n:'Bass resonators',d:'Wall-mounted resonators that make the floor hum.',c:500,v:5},
{id:'posters',n:'Holo posters',d:'Glowing gig posters that loop little animations.',c:300,v:4},
{id:'lava',n:'Gravity lounge',d:'Five floating lounge chairs and a wall TV playing music videos. Shoppers sit down, light up and chill.',c:600,v:6},
{id:'vend',n:'Fuel & soda dispenser',d:'Sodas for humans, coolant shots for robots. Small sales all day.',c:450,v:2},
{id:'coffee',n:'Synth-caf bar',d:'Synthetic coffee sales, and shoppers with a cup wait longer in line. Includes a barista bot.',c:1100,v:4},
{id:'rack8',n:'Data chip rack',d:'Capture the data chip share of demand.',c:400,v:0},
{id:'cass',n:'Cassette wall',d:'A wall of retro cassette tapes. Captures cassette demand, and tape fans browse it.',c:700,v:0},
{id:'booth',n:'Neural listening pod',d:'Preview albums straight into your brain: +7% buy chance.',c:1200,v:8},
{id:'neon',n:'Holo sign',d:'A spinning holographic record in the window.',c:900,v:7},
{id:'mirror',n:'Security drones',d:'Cuts shoplifting by 60%.',c:500,v:0},
{id:'ac',n:'Climate field',d:'Customers wait longer in line before walking out.',c:1000,v:4},
{id:'disco',n:'Laser rig',d:'Sweeping lasers. Double vibe while Bot-Pop is hot, and people dance.',c:400,v:5,from:2075},
{id:'arcade',n:'VR cabinet',d:'Kids plug in and hang out. Earns credits every month.',c:1500,v:6,from:2078.5},
{id:'tix',n:'Orbital ticket kiosk',d:'Commission on stadium-station gig tickets every month.',c:2000,v:3},
{id:'video',n:'Hologram stage',d:'A life-size hologram performer dancing above the counter. A huge draw.',c:3000,v:12,from:2081.6},
{id:'bike',n:'Bicycle',d:'A classic Dutch bike. Ride it along the canal in Walk mode.',c:250,v:0},
{id:'skate',n:'Skateboard',d:'A neon-wheeled deck. Cruise the bike lane faster than walking. Kickflips not included.',c:90,v:0},
{id:'moto',n:'Motorcycle',d:'A neon street bike with a growl. Tear down the canal in Walk mode.',c:2500,v:2},
{id:'walkman',n:'Radio Walkman',d:'A pocket radio with 7 AI stations that generate new electronic tracks forever. Change stations anywhere: in the shop, on the street, on your boat.',c:150,v:1},
{id:'decor',n:'Interior designer',d:'Unlocks the Decor picker at the top of this tab: wallpaper, floor and neon colours.',c:600,v:2},
{id:'gun',n:'Pistol',d:'Kept under the counter, just in case. You will know when you need it.',c:800,v:0},
{id:'rod',n:'Fishing rod',d:'Fish the canal from the sidewalk edge in Walk mode. Your catch is sold on the spot.',c:120,v:0},
{id:'hboat',n:'Houseboat',d:'Your own houseboat, moored outside. Go aboard and live in it, or take the wheel and cruise the canal.',c:9000,v:3},
{id:'fish',n:'Neon aquarium',d:'A wall tank of glowing, gene-tweaked fish. Very calming.',c:800,v:4},
{id:'cdr',n:'Neural plug-in racks',d:'Capture neural plug-in demand. Plug-ins sell at a 75% premium.',c:2500,v:2,from:2083.2}];
const S=[
{id:'clerk',n:'Clerk bot',d:'Faster checkout and shorter lines.',w:220,max:3},
{id:'buyer',n:'Buyer AI',d:'Auto-orders a crate by drone whenever a bin drops below 20.',w:260,max:1},
{id:'guard',n:'Security mech',d:'Cuts shoplifting by 70%.',w:200,max:1},
{id:'dj',n:'Fox-head DJ',d:'A masked DJ in a glowing fox head, spinning on a real turntable booth. +8 vibe, and shoppers dance.',w:180,max:1}];
const C=[
{id:'det',n:'Neo Detroit',g:['soul','metal','hiphop'],c:7000},{id:'aus',n:'Mars Colony One',g:['country','rock'],c:6000},
{id:'chi',n:'Lunar City',g:['reggae','jazz','synth'],c:8000},{id:'mia',n:'Neo Miami',g:['disco','rock','newwave'],c:8000},
{id:'atl',n:'New Lagos',g:['soul','hiphop','reggae'],c:7000},{id:'sea',n:'Seattle Arcology',g:['punk','metal','rock'],c:7500},
{id:'la',n:'Neo Tokyo',g:['newwave','disco','synth'],c:11000},{id:'nyc',n:'Undercity NYC',g:['punk','hiphop','jazz'],c:13000},
{id:'lon',n:'Kepler Station',g:['synth','jazz','newwave','country'],c:15000}];
const PM=[{mult:.85,buy:1.1,vis:1.12},{mult:1,buy:1,vis:1},{mult:1.2,buy:.82,vis:.9}];
const STY={corner:{n:'Canal House',d:'Balanced. Synthwave and Chrome Funk to start.',cash:2500,rent:1,slots:['rock','soul'],rep:25},
boutique:{n:'Jordaan Boutique',d:'Classy. Premium prices hurt less, rent is higher.',cash:3000,rent:1.3,slots:['jazz','soul'],rep:30},
dive:{n:'Basement Club',d:'Cheap rent and a loud crowd, but more shoplifting.',cash:1800,rent:.6,slots:['rock','metal'],rep:20}};
const DIFF={easy:{n:'Easy',cash:1.5,vis:1.15,cost:.9},normal:{n:'Normal',cash:1,vis:1,cost:1},hard:{n:'Hard',cash:.7,vis:.9,cost:1.15}};
const PERKS=[
{id:'dig',n:'Crate Digger',d:'+8% buy chance.'},{id:'haggle',n:'Haggler',d:'Crates cost 15% less.'},
{id:'hands',n:'Overclocked',d:'Checkout is 30% faster.'},{id:'talk',n:'Smooth Talker',d:'+50% reputation from every sale.'},
{id:'window',n:'Window Dresser',d:'+6 vibe.'},{id:'union',n:'Bot Whisperer',d:'Wages and maintenance cost 20% less.'},
{id:'patient',n:'Mixtape Line',d:'Customers wait 50% longer in line.'},{id:'lease',n:'Rent Control',d:'Rent is 20% lower.'},
{id:'franchise',n:'Franchise Protocol',d:'Branches earn 20% more.'},{id:'snacks',n:'Snack Bar',d:'Synth-caf and sodas earn 50% more.'},
{id:'fame',n:'Net Celebrity',d:'15% more shoppers.'},{id:'eye',n:'Eagle Eye',d:'Shoplifting halved.'}];
const RS=[
{id:'inv',t:'supply',n:'Inventory AI',d:'Crates cost 10% less.',c:800,mo:2},
{id:'fore',t:'supply',n:'Trend Forecasting',d:"See next year's demand in the Charts tab.",c:600,mo:1},
{id:'hover',t:'supply',n:'Hover Crates',d:'+2 crate slots with no extra rent.',c:1800,mo:3,req:['inv']},
{id:'drones',t:'supply',n:'Drone Fleet',d:'Drones restock low crates on their own. No Buyer AI needed.',c:2500,mo:3,req:['inv']},
{id:'plant',t:'supply',n:'Vinyl Pressing Plant',d:'Press your own records: crates 20% cheaper and immune to shortages.',c:6000,mo:4,req:['drones','hover']},
{id:'feeder',t:'vibe',n:'Pet Auto-Feeder',d:'A little robot keeps Biscuit and Pixel fed, for free.',c:900,mo:2},
{id:'mood',t:'vibe',n:'Mood Lighting',d:'+5 vibe.',c:500,mo:1},
{id:'sonic',t:'vibe',n:'Sonic Branding',d:'A signature shop sound. +8 vibe.',c:1500,mo:2,req:['mood']},
{id:'loyal',t:'vibe',n:'Loyalty Implants',d:'Regulars visit twice as often and give extra rep.',c:2500,mo:2,req:['sonic']},
{id:'express',t:'ops',n:'Express Checkout',d:'Checkout is 25% faster.',c:900,mo:2},
{id:'kiosk',t:'ops',n:'Self-Pay Kiosks',d:'Checkout another 25% faster, and lines stay calmer.',c:2200,mo:3,req:['express']},
{id:'smart',t:'ops',n:'Smart Pricing',d:'Premium pricing barely scares anyone off.',c:1600,mo:2,req:['fore']},
{id:'fos',t:'ops',n:'Franchise OS',d:'Branches earn 15% more.',c:3000,mo:3,req:['smart']}];
const RANKS=[[0,'Garage Hopeful'],[3,'Underground Upstart'],[7,'Scene Staple'],[12,'Cult Favourite'],[18,'Regional Sensation'],[25,'National Headliner'],[33,'Galactic Superstar'],[42,'Hall of Famer']];
const REGS=[
{id:'dave',n:'UNIT-7 "Sevvy"',g:'disco',look:{kind:'robot',style:'antennae',shell:'#e0c060',glow:'#ff4fd8'},hi:['"PROCESSING... THIS SHOP IS OPTIMAL."','"Bot-Pop inventory: SUFFICIENT. Joy.exe running."','"I have shared your location with 4,000 units."'],lo:'"ERROR 404: BOT-POP NOT FOUND."'},
{id:'patty',n:'Glitch Gwen',g:'punk',look:{kind:'cyborg',style:'mohawk',hair:'#1c1c1c',skin:'#ffdbac',shirt:'#1c1c1c',pants:'#7a1a3a',implant:1,glow:'#c6ff4f'},hi:['"Not bad for a corporate-adjacent shop."','"Okay, fine. This place rules."','"My whole hacker crew shops here now."'],lo:'"No Gridpunk? Ugh. Total system failure."'},
{id:'jerome',n:'Dr. Quark',g:'jazz',look:{kind:'human',style:'dome',hair:'#ddd',skin:'#5c3a1e',shirt:'#3d3d6a',pants:'#1c1c1c',implant:1,glow:'#4ff3ff'},hi:['"Your quantum jazz exists in a state of excellence."','"A fine selection, my friend."','"I bring my physics students here now."'],lo:'"No quantum jazz? Or is there, until I look?"'},
{id:'carl',n:'Rusty the Miner Bot',g:'country',look:{kind:'robot',style:'hat',shell:'#c86a3a',glow:'#ffb24f'},hi:['"Well, I\'ll be rewired. Good pickings."','"Y\'all run a fine shop."','"Told the whole Mars mining crew about ya."'],lo:'"No Colony Country? Shoot. My circuits are sad."'},
{id:'rhonda',n:'Nova Vance',g:'rock',look:{kind:'cyborg',style:'visor',hair:'#ff4fd8',skin:'#f1c27d',shirt:'#2a2a5a',pants:'#111'},hi:['"This shop is pure synthwave."','"Best synthwave section in the megacity."','"I\'m never shopping at the auto-mall again."'],lo:'"No synthwave? Are you kidding me?"'},
{id:'lenny',n:'Torque',g:'metal',look:{kind:'robot',style:'horns',shell:'#555d6a',glow:'#ff3a3a'},hi:['"HEAVY. VERY HEAVY. I APPROVE."','"Horns up. Both of my horns."','"My mech crew is coming Saturday."'],lo:'"WHERE IS THE MECH METAL, HUMAN?"'},
{id:'sasha',n:'Echo',g:'synth',look:{kind:'human',style:'halo',hair:'#c6ff4f',skin:'#ffdbac',shirt:'#e8f4ff',pants:'#3a4a6a',implant:1,glow:'#c6ff4f'},hi:['"So peaceful in here. Like floating."','"Your orbital section is out of this world."','"I made you a zero-g mixtape."'],lo:'"No Orbital Ambient? I feel so grounded."'},
{id:'marcus',n:'MC Byte',g:'hiphop',look:{kind:'cyborg',style:'cap',hair:'#111',skin:'#8d5524',shirt:'#ffb24f',pants:'#3a5fa8'},hi:['"You got the freshest uploads in town."','"This shop is fully charged."','"Told the whole grid about you."'],lo:'"No Neuro-Rap? Come on now."'}];
const ALB=[
['Kid Voltage','Midnight Overdrive',2070,'rock'],['Laser Hearts','Neon Boulevard',2072,'rock'],['Analog Ghost','Tape Memories',2075,'rock'],['Kid Voltage','Night Drive',2077,'rock'],['Sunset Protocol','Palm Circuit',2080,'rock'],['Laser Hearts','Forever Analog',2084,'rock'],['Retrograde','Chrome Horizon',2088,'rock'],
['The Servo Brothers','Get Oiled',2070,'soul'],['Lady Hydraulic','Smooth Pistons',2073,'soul'],['Funkatron 5000','Mothership Upgrade',2075,'soul'],['The Servo Brothers','Groove Protocol',2079,'soul'],['Lady Hydraulic','Chrome & Velvet',2083,'soul'],['Jazzy Jett','Slick',2087,'soul'],
['Red Dust Riders',"Mars Ain't Home",2071,'country'],['Dolly Kepler','Low Gravity Heartache',2074,'country'],['Willie Crater','Red Planet Stranger',2076,'country'],['The Terraformers','Dome Town Blues',2080,'country'],['Dolly Kepler','Oxygen & Whiskey',2084,'country'],['Garth Orbit','Colony Line',2089,'country'],
['Miles Quanta','Superposition',2070,'jazz'],['Herbie Hertz','Wave Function',2073,'jazz'],['The Entangled Trio','Spooky Action',2077,'jazz'],['Miles Quanta','Collapse',2082,'jazz'],['Nina Neutrino','Uncertain Blues',2086,'jazz'],
['Lunar Lion','Moon Dub',2072,'reggae'],['Selene Sound System','Crater Echo',2075,'reggae'],['Lunar Lion','Tranquility Riddim',2078,'reggae'],['Bass Base Alpha','Low Orbit Skank',2083,'reggae'],
['UNIT-9','Love.exe',2075,'disco'],['Glitterbot','Saturday Night Firmware',2077,'disco'],['The Synthetic Sisters','Programmed to Dance',2077,'disco'],['UNIT-9','Feel Nothing (Remix)',2078,'disco'],['The Synthetic Sisters','Upgrade Me',2079,'disco'],
['Null Pointer','Crash the Grid',2076,'punk'],['The Firewalls','No Corp No Cry',2077,'punk'],['Null Pointer','Root Access',2079,'punk'],['Static Kids','Blackout City',2081,'punk'],['The Firewalls','Kernel Panic',2084,'punk'],
['Prism Club','Light Years',2078,'newwave'],['The Holograms','Projected',2080,'newwave'],['Ion Harbor','Glass Skyline',2082,'newwave'],['Prism Club','Refraction',2083,'newwave'],['Pale Pixel','Static Love',2086,'newwave'],
['Iron Exoskeleton','Steel Reign',2070,'metal'],['Black Servo','Overload',2072,'metal'],['Titan Grinder','Hydraulic Fury',2076,'metal'],['Iron Exoskeleton','Back in Chrome',2080,'metal'],['Megaton','Torque of Doom',2086,'metal'],['Titan Grinder','Scrap Heaven',2087,'metal'],
['Zero-G','Weightless',2080,'synth'],['Starlight Array','Event Horizon',2081,'synth'],['Zero-G','Free Fall',2084,'synth'],['Kepler Choir','Deep Field',2085,'synth'],['Starlight Array','Sleeping Satellites',2088,'synth'],
['MC Synapse','Brainwaves',2080,'hiphop'],['Grandmaster Flux','The Signal',2082,'hiphop'],['DJ Cortex & MC Synapse','Neural Network',2084,'hiphop'],['Byte Club','Licensed to Compute',2086,'hiphop'],['Public Algorithm','Nation of Servers',2088,'hiphop'],['De La Code','Three Gigs High',2089,'hiphop']];
const SK=['#ffdbac','#f1c27d','#e0ac69','#c68642','#8d5524','#5c3a1e'],SH70=['#2a2a5a','#3a5a7a','#e8f4ff','#5a2a6a','#1c3a3a','#7a7a8a','#ff8a3d'],SH80=['#ff4fd8','#4ff3ff','#b48cff','#c6ff4f','#ffffff','#5a8cff','#ffb24f'],PA=['#2a3446','#3a4a6a','#1c1c2a','#4a2a5a','#5a6478'],HC=['#1c1c2a','#5a3a1e','#e8f4ff','#ff4fd8','#4ff3ff','#c6ff4f'];
const SHELL=['#c8d0dc','#7fa8c9','#e0c060','#c86a6a','#8ac0a0','#9a8ac8'],GLOW=['#4ff3ff','#ff4fd8','#c6ff4f','#ffb24f'];
const ADJ=['Velvet','Chrome','Neon','Electric','Cosmic','Binary','Midnight','Rusty','Atomic','Silver','Polar','Quantum','Crimson'],NOUN=['Androids','Lizards','Protocol','Cowboys','Satellites','Machines','Diamonds','Static','Vipers','Circuits','Comets','Drones'];
const TT1=[''],TT2=[''];
const pick=a=>a[Math.random()*a.length|0],band=()=>`the ${pick(ADJ)} ${pick(NOUN)}`;
const esc=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const lerpK=(k,y)=>{if(y<=k[0][0])return k[0][1];for(let i=1;i<k.length;i++)if(y<=k[i][0]){const a=k[i-1],b=k[i];return a[1]+(b[1]-a[1])*(y-a[0])/(b[0]-a[0])}return k[k.length-1][1]};
const pop=(g,y)=>(g.from&&y<g.from)?0:lerpK(g.k,y);
const fshare=y=>{const v=F.map(f=>Math.max(0,lerpK(f.k,y))),s=v.reduce((a,b)=>a+b,0);return v.map(x=>x/s)};
const cpi=y=>1+(y-2070)*.11,lp=y=>4+(y-2070)*.25;
const money=n=>(n<0?'-$':'$')+Math.round(Math.abs(n)).toLocaleString('en-US');
let st,cust=[],queue=[],parts=[],floats=[],walkers=[],speed=1,paused=true,modal=false,arranging=false,sel=null,sound=false,music=false,serveT=0,restockT=0,tP=0,tab='stock',evQ=[],curEv=null,spawnAcc=0,lastChime=0,noteT=0,walkT=0;
function nm(){return{rev:0,sold:0,snack:0,miss:{},missF:{},stolen:0,angry:0}}
const defCrate=i=>{const r=i>=5?1:0,c=i%5;return{x:70+c*25,y:r?118:98}};
const LOUNGE=[{x:140,y:124},{x:156,y:127},{x:172,y:124},{x:188,y:127},{x:204,y:124}];
const defLay=n=>({crate:[...Array(n)].map((_,i)=>defCrate(i)),booth:{x:207,y:67},arcade:{x:200,y:104},vend:{x:178,y:72},coffee:{x:140,y:126},bean:LOUNGE.map(b=>({...b}))});
function fresh(name,sk,dk){const s=STY[sk]||STY.corner,d=DIFF[dk]||DIFF.normal;
 const o={v:6,name:name||'Groove Records',sty:STY[sk]?sk:'corner',diff:DIFF[dk]?dk:'normal',m:0,mt:0,cash:Math.round(s.cash*d.cash),rep:s.rep,price:1,slots:[...s.slots,null,null],stock:{},up:{},staff:{clerk:0,buyer:0,guard:0,dj:0},br:{},brLast:{},mgr:{},fx:[],mon:nm(),last:null,debt:0,total:{sold:0,rev:0,best:0},done:{},log:[],perks:[],goals:[],yr:null,gDone:0,reg:{},albY:{},albT:{},flags:{},tips:true,real:true,lay:defLay(4),res:{done:[],cur:null,left:0},owner:'Max'};
 s.slots.forEach(id=>o.stock[id]=150);return o}
const yF=()=>2070+(st.m+st.mt/MONTH)/12;
const fx=k=>st.fx.filter(f=>f.k==k&&f.until>st.m).reduce((a,f)=>a*f.v,1);
const RD=id=>!!(st.res&&st.res.done.includes(id)),P=id=>st.perks.includes(id),D=()=>DIFF[st.diff];
const hasF=f=>!f.up||!!st.up[f.up];
const brL=()=>Object.values(st.br).reduce((a,b)=>a+b,0);
const vibe=()=>{let v=0;for(const u of U)if(st.up[u.id]&&u.v)v+=u.v*(u.id=='disco'&&pop(GI.disco,yF())>.8?2:1);return v+(st.staff.dj?8:0)+(P('window')?6:0)+(RD('mood')?5:0)+(RD('sonic')?8:0)+petV()+romV()};
const visits=()=>(24+st.rep*.5+vibe()*1.2+brL()*4)*PM[st.price].vis*fx('visits')*D().vis*(P('fame')?1.15:1);
const crateCost=()=>50*lp(yF())*.45*(RD('plant')?.8:fx('cost'))*D().cost*(P('haggle')?.85:1)*(RD('inv')?.9:1);
const fit=(c,y)=>.55+c.g.reduce((a,id)=>a+pop(GI[id],y),0)/c.g.length;
const brEst=(c,L,y)=>L*(650*cpi(y)*(.5+st.rep/100)*fit(c,y)*(P('franchise')?1.2:1)*(st.mgr[c.id]?1.25:1)*(RD('fos')?1.15:1))-L*260*cpi(y);
const hot=y=>G.filter(g=>pop(g,y)>0).sort((a,b)=>pop(b,y)-pop(a,y));
const dateStr=m=>MON[m%12]+' '+(2070+(m/12|0));
const rankOf=n=>RANKS.filter(r=>n>=r[0]).pop()[1];
const serveDur=()=>2.6/(1+st.staff.clerk*.9)*(P('hands')?.7:1)*(RD('express')?.75:1)*(RD('kiosk')?.75:1);
const albT=i=>ALB[i][1];
const albA=i=>ALB[i][0];
function pickAlb(gid,y){const yi=Math.floor(y);let best=-1,tot=0;const c=[];ALB.forEach((a,i)=>{if(a[3]==gid&&a[2]<=yi){const w=(a[2]==yi?1.6:1)/(1+(yi-a[2]))**1.2;c.push([i,w]);tot+=w}});let r=Math.random()*tot;for(const [i,w] of c){r-=w;if(r<=0)return i}return c.length?c[c.length-1][0]:best}

/* ---------- layout ---------- */
function things(){const L=st.lay,a=st.slots.map((_,i)=>({k:'crate',i,x:L.crate[i].x,y:L.crate[i].y,w:20,h:10}));
 if(st.up.booth){if(L.booth.y<60){const d={x:207,y:67};L.booth=d}a.push({k:'booth',x:L.booth.x,y:L.booth.y,w:14,h:30})}
 if(st.up.arcade)a.push({k:'arcade',x:L.arcade.x,y:L.arcade.y,w:14,h:24});
 if(st.up.vend)a.push({k:'vend',x:L.vend.x,y:L.vend.y,w:14,h:24});
 if(st.up.coffee)a.push({k:'coffee',x:L.coffee.x,y:L.coffee.y,w:26,h:16});
 if(st.up.lava){fixLounge();L.bean.forEach((b,i)=>a.push({k:'bean',i,x:b.x,y:b.y,w:12,h:7}))}
 return a}
const fp=o=>({x:o.x,y:o.y+o.h-6,w:o.w,h:6});
const hit=(a,b)=>a.x<b.x+b.w&&b.x<a.x+a.w&&a.y<b.y+b.h&&b.y<a.y+a.h;
const blocked=(o,sk)=>things().some(t=>!(t.k==sk.k&&t.i===sk.i)&&hit(fp(o),fp(t)));
function findFree(w,h){for(let y=96-h;y<=143-h;y+=4)for(let x=66;x<=220-w;x+=4)if(!blocked({x,y,w,h},{}))return{x,y};return{x:66,y:96-h}}
function ensurePlaced(k){const SZ={booth:[14,30],arcade:[14,24],vend:[14,24],coffee:[26,16]};
 if(SZ[k]){const [w,h]=SZ[k];if(blocked({...st.lay[k],w,h},{k}))st.lay[k]=findFree(w,h)}
 if(k=='lava')st.lay.bean.forEach((b,i)=>{if(blocked({...b,w:12,h:7},{k:'bean',i}))st.lay.bean[i]=findFree(12,7)})}
const spot={crate:i=>({x:st.lay.crate[i].x+10,y:st.lay.crate[i].y+13}),booth:()=>({x:st.lay.booth.x+7,y:st.lay.booth.y+30}),arcade:()=>({x:st.lay.arcade.x+7,y:Math.min(142,st.lay.arcade.y+31)}),vend:()=>({x:st.lay.vend.x+7,y:Math.min(142,st.lay.vend.y+30)}),coffee:()=>({x:st.lay.coffee.x-4,y:st.lay.coffee.y+14}),bean:i=>({x:st.lay.bean[i].x+6,y:st.lay.bean[i].y+5})};

/* ---------- sound & music ---------- */
let ac=null,mG=null,nb=null,mT=null,mStep=0,mNext=0;
function ensureAC(){try{if(!ac)ac=new (window.AudioContext||window.webkitAudioContext)();ac.resume();if(!mG){mG=ac.createGain();mG.gain.value=.55;mG.connect(ac.destination);nb=ac.createBuffer(1,ac.sampleRate*.06|0,ac.sampleRate);const d=nb.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=Math.random()*2-1}}catch(e){}}
function beep(f,d,t=0){if(!sound||!ac)return;try{const o=ac.createOscillator(),g=ac.createGain(),n=ac.currentTime+t;o.type='square';o.frequency.value=f;g.gain.setValueAtTime(.04,n);g.gain.exponentialRampToValueAtTime(.001,n+d);o.connect(g).connect(ac.destination);o.start(n);o.stop(n+d)}catch(e){}}
function chime(){if(tP-lastChime<.15)return;lastChime=tP;beep(1320,.08);beep(1760,.12,.07)}
const midi=n=>440*2**((n-69)/12);
function tone(f,t,d,type,v){const o=ac.createOscillator(),g=ac.createGain();o.type=type;o.frequency.value=f;g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.0001,t+d);o.connect(g).connect(mG);o.start(t);o.stop(t+d+.02)}
function noise(t,v,freq,type){const s=ac.createBufferSource(),f=ac.createBiquadFilter(),g=ac.createGain();s.buffer=nb;f.type=type;f.frequency.value=freq;g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.0001,t+.05);s.connect(f).connect(g).connect(mG);s.start(t)}
/* ---------- generative radio ---------- */
const RSTATIONS=[
 {id:'gfm',n:'Groove FM',d:'synthwave',bpm:[96,108],sc:[0,2,3,5,7,8,10],kick:[0,8],snare:[4,12],hat:'8',bass:'8',bw:'sawtooth',lead:'arp',lw:'square',pad:1},
 {id:'chrome',n:'Chrome 88.1',d:'chrome funk',bpm:[104,114],sc:[0,2,3,5,7,9,10],kick:[0,7,10],snare:[4,12],hat:'16',bass:'funk',bw:'square',lead:'stab',lw:'sawtooth'},
 {id:'luna',n:'Lunar Dub Radio',d:'lunar dub',bpm:[70,78],sc:[0,2,3,5,7,8,10],kick:[0,10],snare:[8],hat:'off',bass:'dub',bw:'sine',lead:'skank',lw:'square',echo:1},
 {id:'bot',n:'Bot-Pop 24/7',d:'bot-pop',bpm:[120,126],sc:[0,2,4,5,7,9,11],kick:[0,4,8,12],snare:[4,12],hat:'open',bass:'oct',bw:'sawtooth',lead:'arp',lw:'square'},
 {id:'grid',n:'Gridpunk Pirate',d:'gridpunk',bpm:[160,174],sc:[0,1,3,5,7,8,10],kick:[0,10],snare:[4,12],hat:'16',bass:'drive',bw:'square',lead:'riff',lw:'sawtooth'},
 {id:'neuro',n:'Neuro-Rap Uplink',d:'neuro-rap',bpm:[84,94],sc:[0,3,5,7,10],kick:[0,3,10],snare:[4,12],hat:'16',bass:'808',bw:'sine',lead:'sparse',lw:'triangle'},
 {id:'orbit',n:'Orbital Drift',d:'orbital ambient',bpm:[64,72],sc:[0,2,4,7,9],kick:[],snare:[],hat:'none',bass:'drone',bw:'sine',lead:'bells',lw:'sine',pad:1,echo:1,vol:2.2}];
const RART=['NEURAL//KID','DJ CORTEX','Synth Mother','OMNI-7','Lady Voltage','The Glitch Choir','KR0NOS','Mira Mix','Byte Club','Echo Unit','PROXY','Velvet Machine'],RW1=['Midnight','Chrome','Neon','Orbital','Quantum','Electric','Digital','Lunar','Binary','Hyper','Canal','Static'],RW2=['Circuit','Drift','Overdrive','Heartbeat','Rain','Signal','Skyline','Protocol','Dream','Pulse','Memory','Groove'];
let rad={on:false,st:0,seed:1,bar:0,trk:null};
function rng(seed){let a=seed>>>0;return()=>{a=a+0x6D2B79F5>>>0;let t=a;t=Math.imul(t^t>>>15,t|1);t^=t+Math.imul(t^t>>>7,t|61);return((t^t>>>14)>>>0)/4294967296}}
function makeTrack(si,seed){const S=RSTATIONS[si],r=rng(seed*7919+si*104729),pk=a=>a[r()*a.length|0],sc=S.sc,deg=i=>{const o=Math.floor(i/sc.length);return sc[((i%sc.length)+sc.length)%sc.length]+12*o};
 const T={S,bpm:S.bpm[0]+r()*(S.bpm[1]-S.bpm[0]),root:33+(r()*12|0),name:`${pk(RART)} - ${pk(RW1)} ${pk(RW2)}`,prog:[0,pk([3,5,4]),pk([5,2,6]),pk([4,3,1])],bass:[],lead:[],ghost:[],hatv:[]};
 for(let i=0;i<16;i++){const b=S.bass;let n=-1;
  if(b=='8')n=i%2==0?0:-1;else if(b=='funk')n=[0,-1,-1,7,-1,-1,0,12,-1,10,-1,0,-1,-1,7,-1][i];else if(b=='dub')n=[0,-1,-1,-1,-1,-1,7,-1,5,-1,-1,-1,3,-1,-1,-1][i];
  else if(b=='oct')n=i%2==0?(i%4==0?0:12):-1;else if(b=='drive')n=i%2==0?0:(r()<.3?7:-1);else if(b=='808')n=[0,-1,-1,0,-1,-1,-1,-1,-1,-1,0,-1,-1,-1,-1,-1][i];else if(b=='drone')n=i==0?0:-1;
  if(n>=0&&r()<.18&&b!='drone')n=pk([0,7,12,10,5]);T.bass.push(n)}
 const L=S.lead;for(let i=0;i<16;i++){let n=null;
  if(L=='arp')n=[0,2,4,7][i%4]+(i>=8&&r()<.5?7:0);else if(L=='stab')n=[2,6,10,13].includes(i)||r()<.08?'c':null;else if(L=='skank')n=i%4==2?'c':null;
  else if(L=='riff')n=r()<.55?pk([0,1,2,4,7]):null;else if(L=='sparse')n=r()<.22?pk([4,5,7,9,11]):null;else if(L=='bells')n=r()<.25?pk([7,9,11,14,16]):null;T.lead.push(n)}
 for(let i=0;i<16;i++){T.ghost.push(r()<.12);T.hatv.push(.5+r()*.5)}T.deg=deg;return T}
function kick(t,v){const o=ac.createOscillator(),g=ac.createGain();o.frequency.setValueAtTime(150,t);o.frequency.exponentialRampToValueAtTime(42,t+.12);g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.0001,t+.3);o.connect(g).connect(mG);o.start(t);o.stop(t+.32)}
function nz(t,v,freq,type,dur){const s=ac.createBufferSource(),f=ac.createBiquadFilter(),g=ac.createGain();s.buffer=nb;s.loop=true;f.type=type;f.frequency.value=freq;g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.0001,t+dur);s.connect(f).connect(g).connect(mG);s.start(t);s.stop(t+dur+.02)}
function voice(f,t,d,type,v,cut){v*=rad.trk&&rad.trk.S.vol||1;const o=ac.createOscillator(),g=ac.createGain(),fl=ac.createBiquadFilter();o.type=type;o.frequency.value=f;fl.type='lowpass';fl.frequency.value=cut||4000;g.gain.setValueAtTime(.0001,t);g.gain.linearRampToValueAtTime(v,t+.008);g.gain.exponentialRampToValueAtTime(.0001,t+d);o.connect(fl).connect(g).connect(mG);o.start(t);o.stop(t+d+.03);
 if(rad.trk&&rad.trk.S.echo&&d<1){const o2=ac.createOscillator(),g2=ac.createGain();o2.type=type;o2.frequency.value=f;const t2=t+60/rad.trk.bpm*.75;g2.gain.setValueAtTime(v*.35,t2);g2.gain.exponentialRampToValueAtTime(.0001,t2+d);o2.connect(g2).connect(mG);o2.start(t2);o2.stop(t2+d+.03)}}
function newTrack(){rad.seed=(Math.random()*1e9)|0;rad.bar=0;rad.trk=makeTrack(rad.st,rad.seed);radioUI()}
function sched(){if(!ac)return;try{if(!rad.trk)newTrack();let T=rad.trk;const sp=60/T.bpm/4;if(mNext<ac.currentTime)mNext=ac.currentTime+.05;
 while(mNext<ac.currentTime+.3){const s=mStep%16,S=T.S;if(s==0&&mStep>0){rad.bar++;if(rad.bar>=32){newTrack();T=rad.trk}}
  const ch=T.prog[(rad.bar>>1)%4],root=T.root+T.deg(ch),sec=(rad.bar>>3)%4,drop=sec==2&&S.kick.length;
  if(S.kick.includes(s)&&!drop)kick(mNext,S.bass=='808'?.5:.42);
  if(S.snare.includes(s)&&!drop)nz(mNext,.16,S.d=='lunar dub'?2500:1800,'bandpass',.12);
  if(T.ghost[s]&&S.snare.length)nz(mNext,.05,2000,'bandpass',.05);
  const hv=T.hatv[s]*.05;if(S.hat=='8'&&s%2==0)nz(mNext,hv,8000,'highpass',.04);else if(S.hat=='16')nz(mNext,hv*.8,8000,'highpass',.03);else if(S.hat=='off'&&s%4==2)nz(mNext,hv,7000,'highpass',.06);else if(S.hat=='open'&&s%4==2)nz(mNext,hv*1.2,7000,'highpass',.16);
  const b=T.bass[s];if(b>=0){const d=S.bass=='808'?sp*6:S.bass=='drone'?sp*16:S.bass=='dub'?sp*3:sp*1.6;voice(midi(root+b),mNext,d,S.bw,S.bass=='808'?.22:S.bass=='drone'?.08:.11,S.bw=='sawtooth'?900:2000)}
  const L=T.lead[s];if(L!=null&&rad.bar%8<7){if(L=='c'){for(const iv of [0,2,4])voice(midi(T.root+24+T.deg(ch+iv)),mNext,sp*(S.lead=='skank'?.7:1.2),S.lw,.022,2600)}else voice(midi(T.root+24+T.deg(ch+L)),mNext,S.lead=='bells'?sp*8:sp*1.5,S.lw,S.lead=='bells'?.04:.025,3000)}
  if(S.pad&&s==0&&rad.bar%2==0)for(const iv of [0,2,4])voice(midi(T.root+12+T.deg(ch+iv)),mNext,sp*30,'triangle',.018,1500);
  mNext+=sp;mStep++}}catch(e){}}
function setMusic(on){music=on;rad.on=on;if(on){ensureAC();if(!rad.trk)newTrack();if(!mT){mNext=0;mT=setInterval(sched,50)}}else{clearInterval(mT);mT=null}radioUI()}
const HP_COLS=[['#ff4fd8','Hot pink'],['#4ff3ff','Cyan'],['#c6ff4f','Acid lime'],['#ffb24f','Sunset orange'],['#b48cff','Lilac'],['#ff4a4a','Cherry red'],['#e8e4dc','Pearl white'],['#ffd24f','Gold'],['#2a2a32','Stealth black']];
function cycleHP(){const i=HP_COLS.findIndex(c=>c[0]==(st.hp||HP_COLS[0][0])),n=HP_COLS[(i+1)%HP_COLS.length];st.hp=n[0];const b=$('#hpB');if(b)b.style.color=n[0];toast(n[1]+' headphones on.',1)}
function tuneRadio(d){const n=st.up.walkman?RSTATIONS.length:1;rad.st=((rad.st+d)%n+n)%n;st.radio=rad.st;rad.trk=null;mStep=0;if(music){newTrack();if(ac)mNext=ac.currentTime+.05}radioUI();beep(900,.03)}
function radioUI(){const el=$('#radio');if(!el||!st)return;if(st.radio!=null&&st.radio!==rad.st&&!music)rad.st=st.radio;const W=st&&st.up.walkman;el.hidden=!W;if(!W)return;const S=RSTATIONS[rad.st];$('#radSt').textContent=S.n;$('#radTr').textContent=music&&rad.trk?`♪ ${rad.trk.name} · ${S.d}`:`Walkman off · ${S.d}`;$('#radPw').textContent=music?'Stop':'Play'}

/* ---------- toasts ---------- */
function toast(msg,nolog){const el=document.createElement('div');el.textContent=msg;const t=$('#toast');t.appendChild(el);while(t.children.length>3)t.firstChild.remove();setTimeout(()=>el.remove(),4500);if(nolog)return;st.log.unshift(MON.some(m=>msg.startsWith(m))?msg:dateStr(st.m)+': '+msg);st.log.length=Math.min(st.log.length,12)}
const TIPS=[[()=>st.flags.ans,'Shoppers with a gold ? have a question. Tap them to help, and they buy more.'],[()=>st.flags.crate,'Crates run out fast. In the Stock tab, tap "+1 crate" to restock.'],[()=>st.slots.filter(Boolean).length>=3,'Put another genre in an empty crate. The Charts tab shows what\'s hot.'],[()=>Object.keys(st.up).length>0,'Buy something in the Shop tab to draw bigger crowds.'],[()=>st.flags.goals,'Open the Goals tab to see this year\'s targets.'],[()=>st.flags.tap,'Tap a shopper on screen to see what they want.'],[()=>st.flags.arr,'Tap Arrange to move crates and furniture around.'],[()=>st.res.cur||st.res.done.length,'Open the Research tab and start your first project.']];
function tipUI(){const el=$('#tip');if(walkOn&&!arranging){el.hidden=false;$('#tipT').textContent=walkTip();return}if(arranging){el.hidden=false;$('#tipT').textContent=sel?'Now tap an empty floor spot to move it there.':'Tap a crate or piece of furniture to pick it up.';return}
 const t=st.tips&&TIPS.find(t=>!t[0]());el.hidden=!t;if(t)$('#tipT').textContent=t[1]}

/* ---------- customers ---------- */
const STATUS={in:'Just walked in.',dig:'Flipping through the crate.',ask:'Has a question for you. Tap them!',sad:"Can't find what they came for.",toBooth:'Heading to the neural pod.',booth:'Previewing an album in the neural pod.',toArc:'Going for the VR cabinet.',arc:'Plugged into VR.',toDance:'Feeling the lasers.',dance:'Dancing!',toBean:'Grabbing a gravity chair.',bean:'Floating in a gravity chair.',toLook:'Checking out the posters.',look:'Checking out the posters.',toCoffee:'Getting a synth-caf first.',coffee:'Ordering a synth-caf.',toVend:'Grabbing a drink.',vend:'Buying a drink.',q:'Waiting in line.',pay:'Paying at the register.',out:'Heading out.'};
const shoppers=()=>cust.filter(c=>!c.del);
const go=(c,s,p)=>{c.st=s;c.tx=p.x;c.ty=p.y};
function browse(c){
 const g=c.g,y=yF(),u=st.stock[g.id]||0,M=st.mon;
 if(!st.slots.includes(g.id)||u<=0){M.miss[g.id]=(M.miss[g.id]||0)+1;st.rep-=u<=0&&st.slots.includes(g.id)?.2:.1;
  if(c.reg&&!st.done['rm'+c.reg+st.m]){st.done['rm'+c.reg+st.m]=1;const r=REGS.find(x=>x.id==c.reg);toast(`${r.n}: ${r.lo}`)}return'miss'}
 let f=c.f;if(!hasF(f)){if(Math.random()<.35)c.f=f=F[0];else{M.missF[f.id]=(M.missF[f.id]||0)+1;st.rep-=.08;return'miss'}}
 if(g.id=='metal'&&Math.random()>fx('metal'))return'browse';
 const pb=st.price==2&&RD('smart')?.95:st.price==2&&st.sty=='boutique'?.91:PM[st.price].buy;
 if(!c.helped&&Math.random()>Math.min(.97,.6*pb*(st.up.booth?1.07:1)*(P('dig')?1.08:1)*(c.reg?1.15:1)*(c.party?1.3:1)))return'browse';
 const q=Math.min(u,Math.round((4+(Math.random()*6|0))*(c.helped?1.4:1)));st.stock[g.id]=u-q;if(u-q<=0)toast(`Your ${g.n} crate is sold out! Restock it in the Stock tab.`);
 c.qty=q;c.amt=q*lp(y)*f.mult*PM[st.price].mult;c.alb=party&&party.alb>=0&&g.id==party.g&&Math.random()<.7?party.alb:pickAlb(g.id,y);
 if(Math.random()<.035*(st.up.mirror?.4:1)*(st.staff.guard?.3:1)*(P('eye')?.5:1)*(st.sty=='dive'?1.4:1)){M.stolen+=q;return'steal'}
 return'buy'}
function pay(c){st.cash+=c.amt;st.mon.rev+=c.amt;st.mon.sold+=c.qty;st.total.sold+=c.qty;st.total.rev+=c.amt;if(party){party.rev+=c.amt;party.sold+=c.qty}st.rep+=.08*(P('talk')?1.5:1);
 const Y=st.yr;Y.sold+=c.qty;Y.rev+=c.amt;Y.genre[c.g.id]=(Y.genre[c.g.id]||0)+c.qty;
 if(c.alb>=0){st.albY[c.alb]=(st.albY[c.alb]||0)+c.qty;st.albT[c.alb]=(st.albT[c.alb]||0)+c.qty}
 if(c.reg&&RD('loyal'))st.rep+=.3;
 if(c.reg){const r=REGS.find(x=>x.id==c.reg),n=st.reg[c.reg]=(st.reg[c.reg]||0)+1;if(n==3||n==8||n==15){st.rep+=3;toast(`${r.n}: ${r.hi[n==3?0:n==8?1:2]}`)}}
 chime()}
function snack(c,amt){const v=amt*cpi(yF())*(P('snacks')?1.5:1);st.cash+=v;st.mon.snack+=v;floats.push({x:c.x,y:c.y-22,t:'+'+Math.max(1,Math.round(v)),c:'#ffd27a',life:1.3});beep(1100,.05)}
function spawn(){
 const y=yF();let g=pickG(y),reg=null;if(party&&party.g&&Math.random()<.6)g=GI[party.g];
 if(Math.random()<.07*(RD('loyal')?2:1)){const el=REGS.filter(r=>pop(GI[r.g],y)>.15&&!cust.some(c=>c.reg==r.id));if(el.length){reg=pick(el);g=GI[reg.g]}}
 const c={g,f:pickF(y),x:238,y:93,st:'in',t:0,bub:null,bt:0,skin:pick(SK),shirt:pick(Math.random()<.5?SH70:SH80),pants:pick(PA),hair:pick(HC),kind:Math.random()<.05?'alien':pick(['robot','robot','cyborg','cyborg','human','human','human']),shell:pick(SHELL),glow:pick(GLOW),implant:Math.random()<.5,walk:0,wait:0,sp:1,carry:0,bean:-1,alb:-1,ask:Math.random()<.18};
 if(reg){Object.assign(c,reg.look);c.reg=reg.id;c.ask=false}else if(c.kind=='human'&&Math.random()<.7)c.spr=pick([1,3,4]);
 c.party=!!party;if(party)party.guests++;
 if(shoppers().length>=(party?16:10)){if(browse(c)=='buy')pay(c);return}
 let i=st.slots.indexOf(g.id);if(i<0)i=Math.random()*st.slots.length|0;const p=spot.crate(i);c.btx=p.x+(Math.random()*6-3);c.bty=p.y+Math.random()*2;if(c.f.id=='cas'&&st.up.cass){c.btx=76+Math.random()*108;c.bty=97+Math.random()*2}
 if(st.up.coffee&&Math.random()<.22)go(c,'toCoffee',spot.coffee());else{c.tx=c.btx;c.ty=c.bty}
 cust.push(c)}
function pickG(y){const gs=G.filter(g=>pop(g,y)>0),w=g=>pop(g,y)*fx('g_'+g.id);let r=Math.random()*gs.reduce((a,g)=>a+w(g),0);for(const g of gs){r-=w(g);if(r<=0)return g}return gs[0]}
function pickF(y){const s=fshare(y);let r=Math.random();for(let i=0;i<F.length;i++){r-=s[i];if(r<=0)return F[i]}return F[0]}
function delivery(id){const i=st.slots.indexOf(id);if(i<0||cust.filter(c=>c.del).length>=2)return;const p=spot.crate(i);cust.push({del:1,st:'dIn',x:238,y:93,tx:p.x,ty:p.y,skin:pick(SK),shirt:'#5a6b3a',pants:'#3a3a2a',hair:'#2a1a10',style:'cap',g:{hair:'cap',c:'#b98a52'},walk:0,sp:1.4,carry:3,t:0,bean:-1})}
function leave(c,b){c.st='out';c.tx=238;c.ty=93;c.bub=b;c.bt=1.8;c.hide=false;c.bean=-1}
function step(c,dt){const dx=c.tx-c.x,dy=c.ty-c.y,d=Math.hypot(dx,dy),v=18*c.sp*dt;c.moving=d>.5;if(d<=v){c.x=c.tx;c.y=c.ty;c.moving=false;return true}c.x+=dx/d*v;c.y+=dy/d*v;c.walk+=dt;return false}
function afterBuy(c){if(st.up.booth&&!cust.some(o=>o.st=='booth'||o.st=='toBooth')&&Math.random()<.4)return go(c,'toBooth',spot.booth());c.st='q';queue.push(c)}
// The light-up dance floor: a couple of customers are always grooving on it.
const DFLOOR={x:72,y:133,w:60,h:10};
const onFloor=(x,y)=>x>=DFLOOR.x-2&&x<=DFLOOR.x+DFLOOR.w+2&&y>=DFLOOR.y-2&&y<=DFLOOR.y+DFLOOR.h+2;
const dancers=()=>cust.filter(o=>o.floor&&(o.st=='dance'||o.st=='toDance')).length;
function toFloor(c){c.floor=1;return go(c,'toDance',{x:DFLOOR.x+5+Math.random()*(DFLOOR.w-10),y:DFLOOR.y+3+Math.random()*(DFLOOR.h-4)})}
function idle(c){const r=Math.random(),y=yF();
 if(party&&Math.random()<.65)return go(c,'toDance',{x:90+Math.random()*95,y:118+Math.random()*22});
 if(dancers()<(st.staff.dj?3:2)&&Math.random()<.7)return toFloor(c);
 if(st.up.arcade&&!cust.some(o=>o.st=='arc'||o.st=='toArc')&&r<.3)return go(c,'toArc',spot.arcade());
 if(st.up.vend&&!cust.some(o=>o.st=='vend'||o.st=='toVend')&&r<.45)return go(c,'toVend',spot.vend());
 if(st.up.disco&&pop(GI.disco,y)>.5&&r<.65)return toFloor(c);
 if(st.up.lava&&r<.85){const fr=st.lay.bean.map((_,j)=>j).filter(freeChair);if(fr.length){const i=pick(fr);c.bean=i;return go(c,'toBean',spot.bean(i))}}
 if(r<.9)return go(c,'toLook',{x:76+Math.random()*110,y:95});
 leave(c,null)}
const timed={toBooth:['booth',3,2],toArc:['arc',3,3],toDance:['dance',3,2],toBean:['bean',7,8],toLook:['look',1.5,1.5],in:['dig',2.4,2.4],toCoffee:['coffee',1.2,.6],toVend:['vend',1,.5]};
function sim(dt){
 petSim(dt);partySim(dt);
 if(walkOn&&pl.dance&&scene=='in'&&!pl.moving&&onFloor(pl.x,pl.y))for(const c of cust)if(c.st=='dance'&&c.bt<=0&&Math.random()<dt*.25){c.bub='h';c.bt=1.2}
 st.mt+=dt;{const df=1-.6*Math.cos(2*Math.PI*st.mt/MONTH);if(Math.random()<dt*visits()/MONTH*df*(party?3.2:1))spawn()}
 const pat=(12+(st.up.ac?6:0)+(RD('kiosk')?4:0))*(P('patient')?1.5:1);
 queue.forEach((c,i)=>{c.tx=66+i*8;c.ty=112});
 for(const c of cust){c.bt-=dt;const at=c.hide||step(c,dt);
  if(timed[c.st]){if(at){const [s,a,b]=timed[c.st];c.st=s;c.t=a+Math.random()*b;if(s=='booth')c.hide=true;if(s=='dance'&&c.floor)c.t=8+Math.random()*7}continue}
  if(c.t>0)c.t-=dt;
  switch(c.st){
  case'ask':if(c.t<=0)autoAnswer(c);break;
  case'dig':if(c.t<=0){if(c.ask&&!c.asked){c.asked=1;c.q=makeQ(c);c.st='ask';c.t=12;c.bub='ask';c.bt=12;break}const o=browse(c);if(o=='buy'){c.carry=1;afterBuy(c)}else if(o=='steal'){c.carry=1;leave(c,'!');c.sp=2.2}else if(o=='miss'){c.st='sad';c.t=1.6;c.bub='want';c.bt=1.6}else idle(c)}break;
  case'sad':if(c.t<=0)leave(c,null);break;
  case'booth':if(c.t<=0){c.hide=false;c.st='q';queue.push(c)}break;
  case'coffee':if(c.t<=0){snack(c,1.5);c.cup=1;c.st='in';c.tx=c.btx;c.ty=c.bty}break;
  case'vend':if(c.t<=0){snack(c,1);c.can=1;leave(c,'h')}break;
  case'arc':case'dance':if(c.t<=0)leave(c,'h');break;
  case'bean':case'look':if(c.t<=0)leave(c,null);break;
  case'q':c.wait+=dt;if(queue[0]!==c&&c.wait>pat+(c.cup?8:0)){queue.splice(queue.indexOf(c),1);st.stock[c.g.id]=(st.stock[c.g.id]||0)+c.qty;st.rep-=.4;st.mon.angry++;c.carry=0;leave(c,'x')}break;
  case'dIn':if(at){c.st='dDrop';c.t=.7;c.carry=0}break;
  case'dDrop':if(c.t<=0)leave(c,null);break;
  case'out':if(at)c.dead=true;break}}
 const h=queue[0];
 if(h&&h.st=='q'&&Math.hypot(h.x-h.tx,h.y-h.ty)<1.5){h.st='pay';serveT=0}
 if(h&&h.st=='pay'&&atReg()){serveT+=dt;if(serveT>=serveDur()){queue.shift();pay(h);h.carry=2;floats.push({x:h.x,y:h.y-22,t:'+'+Math.round(h.amt),c:'#7dff6a',life:1.8});const fr=st.up.lava?st.lay.bean.map((_,j)=>j).filter(freeChair):[];if(dancers()<2&&Math.random()<.45){toFloor(h);h.bub='h';h.bt=1.5}else if(fr.length&&Math.random()<.4){h.bean=pick(fr);go(h,'toBean',spot.bean(h.bean));h.bub='h';h.bt=1.5}else if(st.up.vend&&Math.random()<.15){go(h,'toVend',spot.vend());h.bub='h';h.bt=1.5}else leave(h,'h');serveT=0}}
 cust=cust.filter(c=>!c.dead);
 for(const f of floats){f.y-=7*dt;f.life-=dt}floats=floats.filter(f=>f.life>0);
 st.rep=Math.max(0,Math.min(100,st.rep));
 if((st.staff.buyer||RD('drones'))&&(restockT+=dt)>1){restockT=0;for(const id of st.slots)if(id&&(st.stock[id]||0)<20&&st.cash>=crateCost()){st.cash-=crateCost();st.stock[id]=(st.stock[id]||0)+50;delivery(id)}}
 if(st.mt>=MONTH/2&&!st.done['r'+st.m]){st.done['r'+st.m]=1;if(!st.done['s'+st.m]&&Math.random()<.32*(st.diff=='hard'?1.3:1))queueEv(pick(RE)())}
 if(st.mt>=MONTH){st.mt-=MONTH;monthEnd()}}

/* ---------- goals, perks, years ---------- */
function makeGoals(){const y=2070+(st.m/12|0),v=visits()*12,k=cpi(y),out=[],hs=hot(y),tot=hs.reduce((a,g)=>a+pop(g,y),0);
 const pool=[
  ()=>({t:`Sell ${Math.round(v*2/50)*50} records this year`,k:'sold',n:Math.round(v*2/50)*50}),
  ()=>{const n=Math.min(95,Math.round(st.rep/5)*5+15);return{t:`Reach ${n} reputation`,k:'rep',n}},
  ()=>{const n=Math.round(v*2*lp(y)*.9/500)*500;return{t:`Make ${money(n)} in record sales this year`,k:'rev',n}},
  ()=>{const g=hs[Math.random()*Math.min(3,hs.length)|0],n=Math.max(50,Math.round(v*2*pop(g,y)/tot*.8/10)*10);return{t:`Sell ${n} ${g.n} records`,k:'genre',g:g.id,n}},
  ()=>{const u=U.find(u=>!st.up[u.id]&&!(u.from&&y<u.from)&&u.c*k<=Math.max(1500,st.cash*2));return u&&{t:`Install: ${u.n}`,k:'up',id:u.id,n:1}},
  ()=>st.rep>=35&&{t:'Open or expand a branch',k:'br',n:brL()+1},
  ()=>({t:'Finish 3 months in a row in profit',k:'streak',n:3}),
  ()=>({t:'Finish a research project',k:'res',n:st.res.done.length+1})];
 const idx=[...pool.keys()].sort(()=>Math.random()-.5);
 for(const i of idx){const g=pool[i]();if(g&&!out.some(o=>o.k==g.k))out.push({...g,done:0});if(out.length==3)break}
 return out}
function gProg(g){const Y=st.yr;return g.k=='sold'?Y.sold:g.k=='rev'?Y.rev:g.k=='genre'?(Y.genre[g.g]||0):g.k=='rep'?st.rep:g.k=='up'?(st.up[g.id]?1:0):g.k=='br'?brL():g.k=='streak'?Y.bestStreak:g.k=='res'?st.res.done.length:0}
function checkGoals(){for(const g of st.goals||[])if(!g.done&&gProg(g)>=g.n){g.done=1;st.gDone++;const r=Math.round(400*cpi(yF())*(1+st.m/80));st.cash+=r;st.rep=Math.min(100,st.rep+3);toast(`Goal complete: ${g.t}! +${money(r)}`);beep(784,.1);beep(1047,.15,.1)}}
function newYear(){const y=2070+(st.m/12|0);st.yr={sold:0,rev:0,genre:{},streak:0,bestStreak:0};st.albY={};st.goals=makeGoals();
 const nr=ALB.map((a,i)=>i).filter(i=>ALB[i][2]==y);if(nr.length)toast(`New releases in ${y}: ${nr.slice(0,3).map(albT).join(', ')}${nr.length>3?'…':''}`)}
function perkChoice(){const av=PERKS.filter(p=>!st.perks.includes(p.id)),ch=[];while(ch.length<3&&av.length)ch.push(av.splice(Math.random()*av.length|0,1)[0]);if(!ch.length)return;
 queueEv({t:`${2070+(st.m/12|0)}: pick a perk`,x:'A new year, a new trick up your sleeve. Perks last the rest of the game.',o:ch.map(p=>({l:`${p.n}: ${p.d}`,f:()=>{st.perks.push(p.id);return`Perk unlocked: ${p.n}.`}}))})}

/* ---------- months & events ---------- */
function monthEnd(){
 const y=yF(),k=cpi(y),M=st.mon;
 const rent=(120+(st.up.bins||0)*40)*k*STY[st.sty].rent*D().cost*(P('lease')?.8:1);
 const wages=(S.reduce((a,s)=>a+(st.staff[s.id]||0)*s.w,0)+(st.up.coffee?150:0)+Object.keys(st.mgr).length*300)*k*(P('union')?.8:1);
 const vInc=vendIncome()*(.8+Math.random()*.4),passive=((st.up.arcade?70:0)+(st.up.tix?160:0))*k+vInc;if(vInc>0)st.mon.vend=vInc;
 let brNet=0;for(const c of C){const L=st.br[c.id];if(!L)continue;let p=brEst(c,L,y)*(.85+Math.random()*.3);const r=Math.random();
  if(r<(st.mgr[c.id]?.02:.07)){const loss=Math.abs(brEst(c,L,y))*.8+200*k;p-=loss;toast(`Break-in at the ${c.n} branch cost ${money(loss)}.`)}
  else if(r>.96){const g=300*k*L;p+=g;toast(`The ${c.n} branch hosted a packed in-store signing: +${money(g)}.`)}
  st.brLast[c.id]=p;brNet+=p}
 st.cash+=passive+brNet-rent-wages;
 st.rep+=(Math.min(100,15+vibe()*1.4)-st.rep)*.03;st.rep=Math.max(0,Math.min(100,st.rep));
 const net=M.rev+M.snack+passive+brNet-rent-wages;st.total.best=Math.max(st.total.best,net);
 st.yr.streak=net>0?st.yr.streak+1:0;st.yr.bestStreak=Math.max(st.yr.bestStreak,st.yr.streak);
 st.last={...M,rent,wages,passive,brNet,net,label:dateStr(st.m)};
 toast(`${dateStr(st.m)}: records ${money(M.rev)}, snacks ${money(M.snack)}, branches ${money(brNet)}, rent & wages ${money(rent+wages)}`);
 const RR=st.res;if(RR.cur){RR.left--;if(RR.left<=0){const r=RS.find(x=>x.id==RR.cur);RR.done.push(r.id);RR.cur=null;if(r.id=='hover')for(let j=0;j<2;j++){const i=st.lay.crate.length,d=defCrate(i);st.lay.crate.push(blocked({...d,w:20,h:10},{})?findFree(20,10):d);st.slots.push(null)}toast(`Research complete: ${r.n}! ${r.d}`);beep(880,.1);beep(1320,.15,.1)}}
 checkGoals();
 if(st.cash<0){st.debt++;if(st.debt>=3)queueEv(donRescue());else toast(`You're in the red. ${3-st.debt} month${st.debt==2?'':'s'} before the bank takes the keys. Don Vinnie at the Lucky 7 is always "happy to help".`)}else st.debt=0;
 st.m++;st.mon=nm();st.fx=st.fx.filter(f=>f.until>st.m);
 if(st.m>=END_M)return over(true);
 monthStart();save();renderTab()}
function monthStart(){
 const y=2070+st.m/12,yp=y-1/12;
 if(st.m%12==0){const done=st.goals.filter(g=>g.done).length;toast(`${y}! Last year you finished ${done} of 3 goals. Top sellers now: ${hot(y).slice(0,3).map(g=>g.n).join(', ')}.`);newYear();perkChoice()}
 for(const g of G)if(g.from&&g.from>yp&&g.from<=y)toast('New genre: '+g.news);
 if(st.m%12==3){st.done['s'+st.m]=1;queueEv({t:"King's Day",x:'The whole city turns orange, and every street along the canals becomes a flea market. Want to set up a record stall out front?',o:[{l:`Run a street stall (${money(150*K())})`,f:()=>{st.cash-=150*K();const g=Math.round((500+Math.random()*700)*K());st.cash+=g;st.rep+=4;return`You sold old stock from the canal bank all day. +${money(g)}, and half the city saw your shop.`}},{l:'Stay inside',f:()=>{st.fx.push({k:'visits',v:1.1,until:st.m+1});return'The orange crowds wander in anyway. A busy month.'}}]})}
 if(st.m%12==9){st.fx.push({k:'visits',v:1.15,until:st.m+1});toast('Amsterdam Dance Event week! The city is packed with DJs and dancers. More shoppers this month.')}
 const e=SE[st.m];if(e){st.done['s'+st.m]=1;e()}
 if(!st.flags.robbed&&st.m>=10&&!e&&(Math.random()<.22||st.m>=30))startRobbery()}
function queueEv(e){evQ.push(e);if(!modal)nextEv()}
function nextEv(){curEv=evQ.shift();if(!curEv)return;ovOpen(`<h2>${esc(curEv.t)}</h2><p>${esc(curEv.x)}</p><div class="btns">${curEv.o.map((o,i)=>`<button data-a="ev:${i}"${i==0?' class="on"':''}>${esc(o.l)}</button>`).join('')}</div>`)}
const K=()=>cpi(yF());
function addG(id,u){if(!st.slots.includes(id)){const i=st.slots.indexOf(null);if(i<0)return false;st.slots[i]=id}st.stock[id]=(st.stock[id]||0)+u;return true}
const RE=[
()=>{const g=hot(yF())[0],l=pick(['OmniSound Corp','Starlight Media','MegaMusic Inc.','Helix Records','Sunburst Industries']);return{t:'Label rep at the door',x:`A rep from ${l} wants your window for a hologram ad of their new ${g.n} release. They'll throw in two free crates.`,o:[{l:'Take the deal',f:()=>addG(g.id,100)?`Two crates of ${g.n} added. Customers love the hologram.`:(st.cash+=300*K(),'No free crate slot, so they paid you for window space instead.')},{l:'No thanks',f:()=>'The rep shrugs and teleports to the mall. Well, takes the tube.'}]}},
()=>({t:'Pirated neural files',x:`A shady android offers a batch of pirated neural plug-ins for ${money(250*K())}. Fast money, if the copyright drones don't notice.`,o:[{l:'Buy the batch',f:()=>{st.cash-=250*K();if(Math.random()<.6){const g=900*K();st.cash+=g;return`They sold out in a week. You made ${money(g)}.`}const fi=1000*K();st.cash-=fi;st.rep-=8;return`Busted by a copyright drone. ${money(fi)} fine, and it hit the newsfeeds.`}},{l:'Send it away',f:()=>{st.rep+=1;return'You kept it clean.'}}]}),
()=>{const ids=st.slots.filter(Boolean),id=pick(ids.length?ids:['rock']);return{t:'Canal leak!',x:`Canal water is seeping into the basement, right over your ${GI[id].n} stock.`,o:[{l:`Call a repair bot (${money(400*K())})`,f:()=>{st.cash-=400*K();return'Patched in seconds. Not a sleeve got wet.'}},{l:'Grab a mop',f:()=>{const l=Math.floor((st.stock[id]||0)*.4);st.stock[id]=(st.stock[id]||0)-l;return`You saved most of it, but ${l} ${GI[id].n} records are soaked.`}}]}},
()=>({t:'Ancient vinyl',x:`Someone brings in what they swear is a real vinyl record from the year 2020. They want ${money(300*K())}.`,o:[{l:'Buy it',f:()=>{st.cash-=300*K();if(Math.random()<.5){const g=1100*K();st.cash+=g;st.rep+=3;return`Genuine! A museum bot paid ${money(g)}.`}return'It was a 3D-printed fake. Lesson learned.'}},{l:'Pass',f:()=>'You wish them luck at the scrap market.'}]}),
()=>({t:'AI stream host',x:'The most popular AI host on the music feeds offers to plug your shop.',o:[{l:`Pay for the plug (${money(250*K())})`,f:()=>{st.cash-=250*K();st.rep+=8;return'Your shop trended for a week. Rep up.'}},{l:'Offer a giveaway instead',f:()=>{const id=st.slots.find(s=>s&&st.stock[s]>=20);if(!id)return'You had nothing to give away. The AI moved on.';st.stock[id]-=20;st.rep+=5;return`You gave away 20 ${GI[id].n} records. Viewers loved it.`}}]}),
()=>({t:'MegaCorp auto-store',x:'A fully automated MegaCorp music store just opened down the block. No staff, no soul, very cheap.',o:[{l:`Throw a block party (${money(600*K())})`,f:()=>{st.cash-=600*K();st.rep+=6;return'Humans, cyborgs and robots all showed up for you.'}},{l:'Ignore them',f:()=>{st.fx.push({k:'visits',v:.85,until:st.m+3});return'Foot traffic will be down for a few months.'}}]}),
()=>{const b=band();return{t:'Android pop star in aisle 3',x:`The lead android of ${b} is flipping through your crates.`,o:[{l:'Ask for a signed holo-photo',f:()=>{st.rep+=6;return'The holo-photo spins behind the register. People come just to see it.'}},{l:'Play it cool',f:()=>{st.rep+=3;return'They bought a stack of records and mentioned you on the feeds.'}}]}},
()=>({t:'Estate sale haul',x:`A family is selling great-grandpa's huge record collection for ${money(350*K())}.`,o:[{l:'Buy it all',f:()=>{st.cash-=350*K();let n=0;for(const id of st.slots)if(id){st.stock[id]=(st.stock[id]||0)+40;n++}return n?`Added 40 records to each of your ${n} crates.`:'You bought it, but had no crates to fill.'}},{l:'Pass',f:()=>'Somebody else got a great deal.'}]}),
()=>{const b=band();return{t:'In-store gig',x:`Local band ${b} wants to play a set in your shop on Saturday.`,o:[{l:'Host the gig',f:()=>{st.rep+=5*(st.sty=='dive'?1.5:1);if(Math.random()<.25){st.cash-=300*K();return`Packed house! Also one shattered holo-panel (${money(300*K())}).`}return'Packed house and a great night.'}},{l:'Decline',f:()=>'Maybe next time.'}]}},
()=>({t:'Solar flare warning',x:'A solar flare is coming. It could fry your electronics.',o:[{l:`Install shielding (${money(300*K())})`,f:()=>{st.cash-=300*K();return'Shielded. The flare passed without a flicker.'}},{l:'Risk it',f:()=>{if(Math.random()<.5){const f=900*K();st.cash-=f;return`The flare fried your register and two clerk bots. Repairs: ${money(f)}.`}return'The flare missed you. Lucky.'}}]}),
()=>({t:'Robot rights rally',x:'A robot rights march is passing your shop. The marchers would love a rest stop.',o:[{l:`Hand out free coolant (${money(200*K())})`,f:()=>{st.cash-=200*K();st.rep+=5;return'The robots chanted your shop name for three blocks.'}},{l:'Keep the doors shut',f:()=>{st.rep-=2;return'A few marchers posted angry reviews.'}}]})];
const SE={
46:()=>queueEv({t:'Vinyl shortage',x:"The last petroleum plant on Earth just shut down, and vinyl is scarce. Wholesale crate costs will jump 40% for the next 8 months.",o:[{l:'Stockpile now (2 crates per bin)',f:()=>{let n=0;for(const id of st.slots)if(id&&st.cash>=crateCost()*2){st.cash-=crateCost()*2;st.stock[id]=(st.stock[id]||0)+100;n++}st.fx.push({k:'cost',v:1.4,until:st.m+8});return`Stocked up ${n} crates at the old price.`}},{l:'Ride it out',f:()=>{st.fx.push({k:'cost',v:1.4,until:st.m+8});return'Crates cost 40% more for 8 months.'}}]}),
89:()=>{const b=band();queueEv({t:'Gridpunk comes to town',x:`A hacker band called ${b} wants to play a very loud set in your shop, broadcast on every hijacked billboard in the city.`,o:[{l:'Let them play',f:()=>{st.rep+=7;if(Math.random()<.35){st.cash-=350*K();return`Legendary night. Your resonators did not survive (${money(350*K())}).`}return'Legendary night. The whole grid is talking about it.'}},{l:'Not in my shop',f:()=>{st.rep-=1;return'They hacked your sign to say "SELLOUT" for a day.'}}]})},
114:()=>{toast('Retro tape decks are suddenly in every hover-car. Cassette sales will keep climbing.');queueEv({t:'Humans Only backlash',x:'At a Mars stadium game, a "Humans Only" stunt blew up crates of AI-made Bot-Pop. The backlash is spreading. Bot-Pop demand is about to crash.',o:[{l:'Dump the Bot-Pop bin to a wholesaler',f:()=>{const u=st.stock.disco||0;if(!u)return'You had no Bot-Pop stock. Lucky.';const g=u*lp(yF())*.45*.5;st.cash+=g;st.stock.disco=0;const i=st.slots.indexOf('disco');if(i>=0)st.slots[i]=null;return`Sold ${u} Bot-Pop records for ${money(g)}. That crate is free now.`}},{l:'Hold and hope',f:()=>'Bot-Pop crates are going to gather dust.'}]})},
139:()=>toast('HoloTV launched a channel that beams music holograms into homes around the clock. Holowave and Orbital acts are surging. Hologram stage unlocked.'),
158:()=>toast('Neural plug-ins just hit stores: albums you play straight into your implants. Plug-in racks unlocked.'),
188:()=>queueEv({t:'Neural safety hearings',x:'The World Senate is holding hearings on whether Mech Metal plug-ins overload implants. Parents are asking what you stock.',o:[{l:'Move Mech Metal behind the counter',f:()=>{st.rep+=4;st.fx.push({k:'metal',v:.7,until:st.m+6});return'Parents are happy. Mech Metal sales dip for 6 months.'}},{l:'Keep it on the floor',f:()=>{st.rep-=2;st.fx.push({k:'visits',v:1.06,until:st.m+6});return'Some parents grumble, but Mech Metal fans flock to you.'}}]}),
227:()=>toast('Year-end numbers: neural plug-ins outsold retro vinyl this year.'),
239:()=>toast('Last month of the decade. Make it count!')};

/* ---------- end ---------- */
function worth(){const y=yF();let w=st.cash-(st.loan||0);VENDS.forEach((_,i)=>{if(vendOwned(i))w+=vendPrice(i)*.6});for(const c of C)w+=(st.br[c.id]||0)*c.c*cpi(y)*.7;for(const id in st.stock)w+=st.stock[id]*lp(y)*.45;return w}
function over(win){st.over=true;paused=true;save();const w=worth();
 const t=!win?'Repossessed':w<20000?'Corner Shop Hero':w<75000?'Local Legend':w<200000?'Regional Chain Boss':w<500000?'Platinum Mogul':'Vinyl Emperor';
 const top=Object.entries(st.albT).sort((a,b)=>b[1]-a[1])[0];
 ovOpen(`<h2>${win?'The 80s are over':'Game over'}</h2><p>${win?`It's January 2090. ${esc(st.name)} made it through two decades of future music.`:'Three months in the red. The bank changed the locks.'}</p><p>Final title: <b style="color:var(--mu)">${t}</b> · Career rank: <b style="color:var(--mu)">${rankOf(st.gDone)}</b></p><ul><li>Net worth: ${money(w)}</li>${st.loan?`<li>Still owed to Don Vinnie: ${money(st.loan)}</li>`:''}<li>Records sold: ${st.total.sold.toLocaleString('en-US')}</li><li>Goals completed: ${st.gDone}</li><li>Branches: ${Object.keys(st.br).length}</li><li>Best month: ${money(st.total.best)}</li>${top?`<li>All-time best seller: ${esc(albT(+top[0]))} (${top[1]} sold)</li>`:''}</ul><div class="btns"><button class="on" data-a="restart">Play again</button></div>`)}

/* ---------- overlay ---------- */
function ovOpen(h){$('#box').innerHTML=h;$('#ov').hidden=false;modal=true;const b=$('#box button, #box input');b&&b.focus()}
function ovClose(){$('#ov').hidden=true;modal=false;if(evQ.length)nextEv()}
function intro(){let sv=null;try{sv=JSON.parse(localStorage.getItem(KEY))}catch(e){}
 ovOpen(`<h2>Groove Tycoon</h2><p>It's January 2070. Most music gets beamed straight into people's implants, but you've opened a record shop anyway: a narrow old canal house in Amsterdam and two crates of records. In twenty years, will you still be a corner kiosk, or a chain from Neo Tokyo to Mars?</p><ul><li>Fill crates with the genres people want. Tastes shift every year.</li><li>Hit yearly goals, pick perks, and climb the career ranks.</li><li>Serve humans, cyborgs and robots. Arrange your shop, add a synth-caf bar, then open branches across the solar system.</li></ul>
 <label>Your name <input id="ownI" maxlength="12" value="Max"></label>
 <label>Shop name <input id="nmI" maxlength="14" value="Groove Records"></label>
 <label>Shop type <select id="styI">${Object.entries(STY).map(([k,s])=>`<option value="${k}">${s.n}: ${s.d}</option>`).join('')}</select></label>
 <label>Difficulty <select id="difI">${Object.entries(DIFF).map(([k,d])=>`<option value="${k}"${k=='normal'?' selected':''}>${d.n}</option>`).join('')}</select></label>
 <label><input type="checkbox" id="cutI" checked> Play the intro story</label>
 <div class="btns"><button class="on" data-a="start">Open the shop</button>${sv&&!sv.over&&sv.v==6?`<button data-a="cont">Continue (${dateStr(sv.m)})</button>`:''}<button data-a="import" class="ghost">Load save file</button></div>`)}
function save(){try{localStorage.setItem(KEY,JSON.stringify(st))}catch(e){}}

/* ---------- UI ---------- */
function hud(){$('#hDate').textContent=dateStr(st.m);const c=$('#hCash');c.textContent=money(st.cash);c.classList.toggle('neg',st.cash<0);$('#hRep').textContent=Math.round(st.rep);$('#hVibe').textContent=vibe();$('#hRank').textContent=rankOf(st.gDone);$('#hProg').style.width=(st.mt/MONTH*100)+'%'}
function spdUI(){document.querySelectorAll('#spd button[data-a^=speed]').forEach(b=>{const v=+b.dataset.a.split(':')[1];b.classList.toggle('on',v==0?paused:!paused&&v==speed)});const a=$('#arrB');a.classList.toggle('on',arranging);a.textContent=arranging?'Done':'Arrange';const sb=$('#smkB');if(sb){const n=(st.joints||0)+(st.cigs||0);sb.hidden=!n;sb.textContent=`Smoke (${n})`}const wb=$('#walkB');wb.classList.toggle('on',walkOn);wb.textContent=walkOn?'Stop walking':'Walk';const db=$('#danceB');if(db){db.hidden=!walkOn;db.classList.toggle('on',!!pl.dance);db.textContent=pl.dance?'Stop dancing':'Dance'}document.querySelectorAll('#tabs button').forEach(b=>b.classList.toggle('on',b.dataset.a=='tab:'+tab));$('#sndB').textContent='Sound: '+(sound?'on':'off');$('#musB').textContent='Music: '+(music?'on':'off');radioUI();tipUI()}
function arrow(g,y){const d=pop(g,y)-pop(g,y-.5);return d>.03?'<span class="up">▲ rising</span>':d<-.03?'<span class="dn">▼ falling</span>':'steady'}
function tStock(){const y=yF(),hs=hot(y),tot=hs.reduce((a,g)=>a+pop(g,y),0),sh=fshare(y);
 let h=`<div class="pm"><span>Pricing:</span>${['Bargain','Fair','Premium'].map((n,i)=>`<button data-a="price:${i}" class="${st.price==i?'on':''}">${n}</button>`).join('')}</div><p class="note">LP price ${'$'+(lp(y)*PM[st.price].mult).toFixed(2)} · a crate of 50 costs ${money(crateCost())}${fx('cost')>1?' (shortage!)':''}${st.staff.buyer?' · your buyer is auto-restocking':''}</p>`;
 h+=st.slots.map((id,i)=>{if(!id){const o=hs.filter(g=>!st.slots.includes(g.id)).map(g=>`<option value="${g.id}">${g.n} (${Math.round(pop(g,y)/tot*100)}%)</option>`).join('');return`<div class="row"><span class="sw empty"></span><div class="nm"><b>Empty crate</b><small>Pick a genre to stock</small></div><div class="ac">${o?`<select id="sel${i}" aria-label="Genre">${o}</select><button data-a="fill:${i}">Stock it</button>`:'<small>Every genre is stocked</small>'}</div></div>`}
  const g=GI[id],u=st.stock[id]||0;return`<div class="row"><span class="sw" style="background:${g.c}"></span><div class="nm"><b>${g.n}</b><small>${u} in crate${u<20?' <span class="dn">(low!)</span>':''} · ${Math.round(pop(g,y)/tot*100)}% of demand, ${arrow(g,y)}</small></div><div class="ac"><button data-a="crate:${id}:1">+1 crate</button><button data-a="crate:${id}:3">+3</button><button class="ghost" data-a="clear:${i}">Clear</button></div></div>`}).join('');
 const back=Object.keys(st.stock).filter(id=>!st.slots.includes(id)&&st.stock[id]>0);
 if(back.length)h+=`<p class="note">In the back room: ${back.map(id=>`${GI[id].n} ${st.stock[id]}`).join(', ')}</p>`;
 h+=`<h4>Formats</h4><p class="note">${F.map((f,i)=>`${f.n} ${Math.round(sh[i]*100)}% ${hasF(f)?'<span class="up">carried</span>':'<span class="dn">not carried</span>'}`).join(' · ')}</p>`;return h}
function upCost(u){const n=st.up[u.id]||0;return u.c*cpi(yF())*(u.id=='bins'?1+n*.5:1)}
function tUp(){const y=yF();return`${st.up.decor?`<h4>Decor</h4><div class="pm">${DECOR.map(d=>`<button data-a="decor:${d.id}" class="${(st.decor||'era')==d.id?'on':''}">${d.nm}</button>`).join('')}</div>`:''}<p class="note">Vibe ${vibe()}. More vibe brings more shoppers. Tap Arrange to move things around.</p><div class="cards">${U.map(u=>{const n=st.up[u.id]||0,max=u.max||1,c=upCost(u),lock=u.from&&y<u.from;return`<div class="card${n>=max?' own':''}${lock?' lock':''}"><h3>${u.n}${max>1?` (${n}/${max})`:''}</h3><p>${u.d}${u.v?` +${u.v} vibe.`:''}</p><div class="ft">${n>=max?'<span class="up">Owned</span>':lock?`<span>Arrives ${Math.floor(u.from)}</span>`:`<span>${money(c)}</span><button data-a="up:${u.id}"${st.cash<c?' disabled':''}>Buy</button>`}</div></div>`}).join('')}</div>`}
function tStaff(){const k=cpi(yF());return S.map(s=>{const n=st.staff[s.id]||0;return`<div class="row"><span class="sw" style="background:${n?'#2f8a5a':'#1e2742'}"></span><div class="nm"><b>${s.id=='dj'&&n?esc(djN())+' · ':''}${s.n}${s.max>1?` × ${n}`:n?' (hired)':''}</b><small>${s.d} Wage ${money(s.w*k*(P('union')?.8:1))}/month.</small></div><div class="ac">${n?`<button class="ghost" data-a="fire:${s.id}">Let go</button>`:''}${s.id=='dj'&&n?'<button class="ghost" data-a="djname">Rename</button>':''}${n<s.max?`<button data-a="hire:${s.id}">Hire</button>`:''}</div></div>`}).join('')+`<p class="note">You always work the register yourself. Checkout takes ${serveDur().toFixed(1)}s per customer.${st.up.coffee?' Your barista bot comes with the synth-caf bar.':''}</p>`}
function tChain(){const y=yF(),k=cpi(y),nb=Object.keys(st.br).length,need=Math.min(80,40+nb*5),nv=VENDS.filter((_,i)=>vendOwned(i)).length;
 const vend=`<h4>Street vending machines</h4><p class="note">${nv?`You own ${nv} of 6, earning about ${money(vendIncome())} a month.`:'None yet.'} Buy them on the canal street in Walk mode: tap a machine.</p>`+VENDS.map((_,i)=>`<div class="row"><span class="sw" style="background:${vendOwned(i)?'#ff4fd8':'#1e2742'}"></span><div class="nm"><b>${VSPOT[i]}</b><small>${vendOwned(i)?`<span class="up">Owned</span> · about ${money(VINC[i]*k)}/mo`:`For sale ${money(vendPrice(i))} · about ${money(VINC[i]*k)}/mo`}</small></div><div></div></div>`).join('')+'<h4>Branches</h4>';
 return vend+`${st.loan?`<p class="note"><span class="dn">Owed to Don Vinnie: ${money(st.loan)}</span> (zero interest). Repay him at his booth in the Lucky 7.</p>`:''}<p class="note">Branches send profit every month, based on your rep and how well each city's favorite genres sell. Managers add 25% and prevent most break-ins. ${st.rep<need?`<span class="dn">You need rep ${need} to open your next branch.</span>`:''}</p>`+C.map(c=>{const L=st.br[c.id]||0,cost=L?c.c*k*.8*L:c.c*k,f=fit(c,y);
  return`<div class="row"><span class="sw" style="background:${L?'#2f8a5a':'#1e2742'}"></span><div class="nm"><b>${c.n}${L?` · ${['','Shop','Megastore','Flagship'][L]}`:''}</b><small>Loves ${c.g.map(g=>GI[g].n).join(', ')} · city fit ${Math.round(f*100)}% · ${L?`last month ${money(st.brLast[c.id]||0)}`:`est. ${money(brEst(c,1,y))}/mo`}${st.mgr[c.id]?' · managed':''}</small></div><div class="ac">${L&&!st.mgr[c.id]?`<button data-a="mgr:${c.id}">Manager ${money(300*k)}/mo</button>`:''}${L>=3?'<span class="up">Maxed</span>':`<button data-a="${L?'grow':'open'}:${c.id}"${st.cash<cost||(!L&&st.rep<need)?' disabled':''}>${L?'Expand':'Open'} ${money(cost)}</button>`}</div></div>`}).join('')}
function tGoals(){const y=2070+(st.m/12|0),nx=RANKS.find(r=>r[0]>st.gDone),f=(g,v)=>g.k=='rev'?money(v):Math.round(v).toLocaleString('en-US');
 return`<h4>${y} goals</h4>`+st.goals.map(g=>{const p=Math.min(g.n,gProg(g));return`<div class="row"><span class="sw" style="background:${g.done?'#2f8a5a':'#1e2742'}"></span><div class="nm"><b>${esc(g.t)}</b><small>${g.done?'<span class="up">Complete</span>':`${f(g,p)} / ${f(g,g.n)}`}</small><span class="pb"><i style="width:${p/g.n*100}%"></i></span></div><div></div></div>`}).join('')+
 `<p class="note">Goals reset every January. Each one pays cash and reputation.</p><h4>Career</h4><p class="note">Rank: <b>${rankOf(st.gDone)}</b> · ${st.gDone} goal${st.gDone==1?'':'s'} done${nx?` · ${nx[0]-st.gDone} more to ${nx[1]}`:''}</p>
 <h4>Perks</h4>${st.perks.length?st.perks.map(id=>{const p=PERKS.find(x=>x.id==id);return`<p class="note"><b>${p.n}</b>: ${p.d}</p>`}).join(''):'<p class="note">You pick a new perk every January.</p>'}
 <h4>Regulars</h4><p class="note">Regulars (gold star) come back again and again. Keep their genre stocked and they'll spread the word.</p><div class="chips">${REGS.map(r=>`<span class="chip" style="border-color:${GI[r.g].c}">${r.n} · ${st.reg[r.id]?`${st.reg[r.id]} happy visit${st.reg[r.id]==1?'':'s'}`:'not met yet'}</span>`).join('')}</div>`}
function tCharts(){const y=yF(),yi=Math.floor(y),hs=hot(y),tot=hs.reduce((a,g)=>a+pop(g,y),0),sh=fshare(y),L=st.last,mx=pop(hs[0],y)/tot;
 const li=([i,n])=>{const a=ALB[i];return`<li><span class="sw" style="background:${GI[a[3]].c}"></span><span><b>${esc(albT(+i))}</b><small>${esc(albA(+i))} · ${a[2]} · ${GI[a[3]].n}</small></span><em>${n} sold</em></li>`};
 const top=Object.entries(st.albY).sort((a,b)=>b[1]-a[1]).slice(0,10),all=Object.entries(st.albT).sort((a,b)=>b[1]-a[1]).slice(0,5),nr=ALB.map((a,i)=>i).filter(i=>ALB[i][2]==yi);
 let h=`<h4>Your best sellers, ${yi}</h4>${top.length?`<ol class="chart">${top.map(li).join('')}</ol>`:'<p class="note">Nothing sold yet this year.</p>'}`;
 if(nr.length)h+=`<h4>New releases this year</h4><div class="chips">${nr.map(i=>`<span class="chip" style="border-color:${GI[ALB[i][3]].c}">${esc(albT(i))} · ${esc(albA(i))}${st.slots.includes(ALB[i][3])?'':' <span class="dn">(genre not stocked)</span>'}</span>`).join('')}</div>`;
 if(all.length)h+=`<h4>All-time best sellers</h4><ol class="chart">${all.map(li).join('')}</ol>`;
 h+=`<h4>What people want, ${dateStr(st.m)}</h4><div class="bars">${hs.map(g=>{const p=pop(g,y)/tot,ms=L&&L.miss[g.id]||0;return`<div class="bar"><span>${g.n}</span><span class="tr"><i style="width:${p/mx*100}%;background:${g.c}"></i></span><em>${Math.round(p*100)}%${st.slots.includes(g.id)?' · in':ms?` · ${ms} lost`:''}</em></div>`}).join('')}</div>
 ${RD('fore')?`<h4>Forecast for ${yi+1}</h4><div class="bars">${(()=>{const y2=y+1,h2=hot(y2),t2=h2.reduce((a,g)=>a+pop(g,y2),0),m2=pop(h2[0],y2)/t2;return h2.map(g=>{const p=pop(g,y2)/t2;return`<div class="bar"><span>${g.n}</span><span class="tr"><i style="width:${p/m2*100}%;background:${g.c}"></i></span><em>${Math.round(p*100)}%</em></div>`}).join('')})()}</div>`:''}
 <h4>Formats</h4><div class="bars">${F.map((f,i)=>`<div class="bar"><span>${f.n}</span><span class="tr"><i style="width:${sh[i]*100}%;background:${hasF(f)?'var(--te)':'#2a3556'}"></i></span><em>${Math.round(sh[i]*100)}%</em></div>`).join('')}</div>`;
 if(L)h+=`<h4>Last month (${L.label})</h4><p class="note">Sold ${L.sold} records for ${money(L.rev)} · snacks ${money(L.snack)} · branches ${money(L.brNet)} · side income ${money(L.passive)}${L.vend?` (vending ${money(L.vend)})`:''} · rent ${money(L.rent)} · wages ${money(L.wages)} · net ${money(L.net)} · walked out of line ${L.angry} · shoplifted ${L.stolen} · questions answered ${L.helped||0}, unanswered ${L.unanswered||0}</p>`;
 h+=`<h4>Shop log</h4><ul class="log">${st.log.map(l=>`<li>${esc(l)}</li>`).join('')||'<li>Nothing yet.</li>'}</ul>`;return h}
function tRes(){const k=cpi(yF()),R0=st.res;let h=`<p class="note">Research one project at a time. Each takes a few months and unlocks a permanent boost.</p>`;
 if(R0.cur){const r=RS.find(x=>x.id==R0.cur),p=Math.min(1,(r.mo-R0.left+st.mt/MONTH)/r.mo);h+=`<div class="row"><span class="sw" style="background:var(--mu)"></span><div class="nm"><b>Researching: ${r.n}</b><small>${R0.left} month${R0.left==1?'':'s'} left</small><span class="pb"><i style="width:${p*100}%"></i></span></div><div></div></div>`}
 for(const [t,label] of [['supply','Stock & supply'],['vibe','Atmosphere'],['ops','Operations']])h+=`<h4>${label}</h4><div class="cards">`+RS.filter(r=>r.t==t).map(r=>{const done=RD(r.id),cur=R0.cur==r.id,miss=(r.req||[]).filter(q=>!RD(q)),c=r.c*k;return`<div class="card${done?' own':''}${miss.length?' lock':''}"><h3>${r.n}</h3><p>${r.d}</p><div class="ft">${done?'<span class="up">Done</span>':cur?'<span>In progress</span>':miss.length?`<span>Needs ${miss.map(q=>RS.find(x=>x.id==q).n).join(' + ')}</span>`:`<span>${money(c)} · ${r.mo} mo</span><button data-a="res:${r.id}"${st.cash<c||R0.cur?' disabled':''}>Research</button>`}</div></div>`}).join('')+'</div>';
 return h}
function renderTab(){if(tab=='goals')st.flags.goals=1;$('#tabc').innerHTML={stock:tStock,shop:tUp,staff:tStaff,chain:tChain,goals:tGoals,charts:tCharts,research:tRes,pets:tPets,party:tParty}[tab]();spdUI()}

function buyCrate(id,n){const c=crateCost()*n;if(st.cash<c)return toast('Not enough cash for that.',1);st.cash-=c;st.stock[id]=(st.stock[id]||0)+50*n;st.flags.crate=1;delivery(id)}
function setArr(on){if(on&&walkOn)toggleWalk();arranging=on;sel=null;if(on){for(const c of cust)if(c.carry==1&&c.qty)st.stock[c.g.id]=(st.stock[c.g.id]||0)+c.qty;cust=[];queue=[];serveT=0;st.flags.arr=1}else save()}
function act(a,p){
 if(a=='speed'){if(+p==0)paused=true;else{paused=false;speed=+p}}
 else if(a=='arr')setArr(!arranging);
 else if(a=='tab')tab=p;
 else if(a=='crate'){const [id,n]=p.split('|');buyCrate(id,+n)}
 else if(a=='clear')st.slots[+p]=null;
 else if(a=='fill'){const s=$('#sel'+p);if(s&&s.value){st.slots[+p]=s.value;if((st.stock[s.value]||0)<1)buyCrate(s.value,1)}}
 else if(a=='price')st.price=+p;
 else if(a=='up'){const u=U.find(x=>x.id==p),n=st.up[p]||0,c=upCost(u);if(st.cash>=c&&n<(u.max||1)){st.cash-=c;
  if(p=='bins')for(let j=0;j<2;j++){const i=st.lay.crate.length,d=defCrate(i);st.lay.crate.push(blocked({...d,w:20,h:10},{})?findFree(20,10):d);st.slots.push(null)}
  st.up[p]=n+1;ensurePlaced(p);toast(u.n+' installed.');beep(660,.08);beep(990,.1,.08);checkGoals()}}
 else if(a=='hire'){const s=S.find(x=>x.id==p);if((st.staff[p]||0)<s.max){st.staff[p]=(st.staff[p]||0)+1;toast(`Hired a ${s.n.toLowerCase()}.`)}}
 else if(a=='fire')st.staff[p]=Math.max(0,(st.staff[p]||0)-1);
 else if(a=='open'||a=='grow'){const c=C.find(x=>x.id==p),L=st.br[p]||0,cost=L?c.c*K()*.8*L:c.c*K();if(st.cash>=cost&&L<3){st.cash-=cost;st.br[p]=L+1;toast(L?`${c.n} branch expanded.`:`Your ${c.n} branch is open!`);checkGoals()}}
 else if(a=='mgr'){st.mgr[p]=1;toast(`Hired a manager for ${C.find(x=>x.id==p).n}.`)}
 else if(a=='res'){const r=RS.find(x=>x.id==p),c=r.c*K();if(!st.res.cur&&st.cash>=c&&!(r.req||[]).some(q=>!RD(q))&&!RD(p)){st.cash-=c;st.res.cur=p;st.res.left=r.mo;toast(`Research started: ${r.n}. Ready in ${r.mo} month${r.mo>1?'s':''}.`)}}
 else if(a=='ans'){const msg=answerQ(+p);ovClose();if(msg)toast(msg,1)}
 else if(a=='cutskip'){if(cut)endCut()}
 else if(a=='sound'){sound=!sound;if(sound){ensureAC();chime()}}
 else if(a=='music')setMusic(!music);
 else if(a=='radio'){if(p=='pw')setMusic(!music);else tuneRadio(+p)}
 else if(a=='names')st.real=!st.real;
 else if(a=='skiptip')st.tips=false;
 else if(a=='save'){save();toast('Game saved.',1)}
 else if(a=='walkm')toggleWalk();
 else if(a=='dance')toggleDance();
 else if(a=='chess')chessAct(p);
 else if(a=='slot')slotAct(p);
 else if(a=='hp')cycleHP();
 else if(a=='race')raceAct(p);
 else if(a=='pk')pkAct(p);
 else if(a=='hb')hbAct(p);
 else if(a=='rom')romAct(p);
 else if(a=='decor'){st.decor=p;save()}
 else if(a=='djname'){const n=prompt('Name your DJ:',djN());if(n&&n.trim())st.djName=n.trim().slice(0,16)}
 else if(a=='smoke'){if(p)ovClose();smokeAct(p)}
 else if(a=='weed')weedAct(p);
 else if(a=='vend')vendAct(p);
 else if(a=='bj')bjAct(p);
 else if(a=='bossq')bossAct(p);
 else if(a=='feed'){if(p=='both'){feed('dog');feed('cat')}else feed(p)}
 else if(a=='pfeed'){ovClose();feed(p)}
 else if(a=='ppat'){if(modal)ovClose();patPet(p)}
 else if(a=='rename'){petInit();const P0=st.pets[p],n=prompt(`New name for your ${p}?`,P0.n);if(n&&n.trim())P0.n=n.trim().slice(0,12)}
 else if(a=='party'){if(p=='store')throwParty('store',-1);else{const s=$('#relSel');if(s&&s.value!=='')throwParty('release',+s.value)}}
 else if(a=='export')exportSave();
 else if(a=='import')$('#impF').click();
 else if(a=='newq'){paused=true;ovOpen(`<h2>Start over?</h2><p>Your current shop will be lost.</p><div class="btns"><button data-a="restart" class="on">New game</button><button data-a="close">Keep playing</button></div>`)}
 else if(a=='restart'){party=null;walkOn=false;scene='in';bj=null;high=0;volt=0;cv.style.filter='';cust=[];queue=[];evQ=[];arranging=false;intro()}
 else if(a=='close')ovClose();
 else if(a=='start'){const v=($('#nmI').value||'').trim().slice(0,14),ow=($('#ownI').value||'').trim().slice(0,12)||'Max',pc=$('#cutI').checked;st=fresh(v||'Groove Records',$('#styI').value,$('#difI').value);st.owner=ow;newYear();cust=[];queue=[];floats=[];ovClose();if(pc){paused=true;startCut()}else beginGame()}
 else if(a=='cont'){try{const s=JSON.parse(localStorage.getItem(KEY));if(s&&s.v==6)st=s}catch(e){}cust=[];queue=[];ovClose();paused=false}
 else if(a=='ev'){const o=curEv&&curEv.o[+p];curEv=null;const msg=o?o.f():'';ovClose();if(msg)toast(msg);checkGoals()}
 renderTab()}
document.addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b||b.disabled)return;const s=b.dataset.a,i=s.indexOf(':'),a=i<0?s:s.slice(0,i);let p=i<0?'':s.slice(i+1);if(a=='crate')p=p.replace(':','|');act(a,p)});
document.addEventListener('keydown',e=>{if(cut&&!modal){if(e.key==' '||e.key=='Enter'){e.preventDefault();cutAdv()}return}if(e.target.id=='nmI'){if(e.key=='Enter')act('start','');return}if(modal||/INPUT|SELECT/.test(e.target.tagName))return;
 if(e.key==' '){e.preventDefault();act('speed',paused?String(speed):'0')}else if(e.key=='1')act('speed','1');else if(e.key=='2')act('speed','2');else if(e.key=='3')act('speed','4');else if(e.key=='a'||e.key=='A')act('arr','')});
document.addEventListener('visibilitychange',()=>{if(document.hidden&&st&&!st.over)save()});

/* ---------- drawing ---------- */
const R=(x,y,w,h,c)=>{cx.fillStyle=c;cx.fillRect(x|0,y|0,w,h)};
const Rf=(x,y,w,h,c)=>{cx.fillStyle=c;cx.fillRect(Math.round(x*SC)/SC,Math.round(y*SC)/SC,w,h)};
const T=1/SC;
const GL={'$':['.##','#..','.#.','..#','##.'],'?':['##.','..#','.#.','...','.#.'],'!':['.#.','.#.','.#.','...','.#.'],'x':['...','#.#','.#.','#.#','...'],'n':['.##','.#.','.#.','##.','##.'],'h':['...','#.#','###','###','.#.'],'+':['...','.#.','###','.#.','...'],
'0':['###','#.#','#.#','#.#','###'],'1':['.#.','##.','.#.','.#.','###'],'2':['###','..#','###','#..','###'],'3':['###','..#','.##','..#','###'],'4':['#.#','#.#','###','..#','..#'],'5':['###','#..','###','..#','###'],'6':['###','#..','###','#.#','###'],'7':['###','..#','.#.','.#.','.#.'],'8':['###','#.#','###','#.#','###'],'9':['###','#.#','###','..#','###']};
const glyph=(ch,x,y,c)=>(GL[ch]||[]).forEach((r,j)=>[...r].forEach((p,i)=>p=='#'&&R(x+i,y+j,1,1,c)));
const txt=(s,x,y,c)=>{[...s].forEach((ch,i)=>{glyph(ch,x+i*4+1,y+1,'#000');glyph(ch,x+i*4,y,c)})};
const MET='#9aa6b8',MDK='#4a5468';
function drawDanceFloor(){const F=DFLOOR,cols=['#ff4fd8','#4ff3ff','#c6ff4f','#ffb24f','#b48cff'],beat=tP*2|0;
 R(F.x-1,F.y-1,F.w+2,F.h+2,'#05060c');
 for(let row=0;row<2;row++)for(let col=0;col<6;col++){const on=(col+row+beat)%3==0||(col*7+row*3+beat)%5==0,c=cols[(col+row*2+beat)%5],tx=F.x+col*10,ty=F.y+row*5;
  R(tx,ty,10,5,c);if(!on)R(tx,ty,10,5,'rgba(5,6,12,.82)');else{R(tx,ty,10,5,'rgba(0,0,0,.2)');R(tx+1,ty+1,3,1,'rgba(255,255,255,.4)')}Rf(tx,ty,10,T,on?'rgba(255,255,255,.35)':'rgba(255,255,255,.08)')}
 Rf(F.x-1,F.y-1,F.w+2,T,'#4ff3ff');Rf(F.x-1,F.y+F.h+1-T,F.w+2,T,'#ff4fd8')}
// A dance move for time t: bounce, spin and shuffle, switching every 8 beats.
function dancePose(t,seed=0){const b=t*2+seed,mv=Math.floor(b/8)%3,bob=-Math.round(Math.abs(Math.sin(b*Math.PI))*2);
 if(mv==0)return{dx:0,dy:bob,face:0,moving:true,walk:b/4};
 if(mv==1)return{dx:0,dy:Math.round(bob*.5),face:[0,3,1,2][Math.floor(b)%4],moving:false,walk:0};
 return{dx:Math.round(Math.sin(b*Math.PI*.5)*2),dy:Math.round(bob*.5),face:Math.cos(b*Math.PI*.5)<0?2:3,moving:true,walk:b/4}}
// The player character, dancing when dance mode is on.
function hero(x,y,face){if(!pl.dance||pl.moving)return person(x,y,{...OWN,moving:pl.moving,walk:pl.walk,face});
 const d=dancePose(tP);person(x+d.dx,y+d.dy,{...OWN,moving:d.moving,walk:d.walk,face:d.face});
 for(let i=0;i<2;i++){const k=(tP*.8+i*.5)%1,c=i?`rgba(79,243,255,${1-k})`:`rgba(255,79,216,${1-k})`,nx=Math.round(x+5-i*12+Math.sin(tP*3+i)*2),ny=Math.round(y-22-k*10);R(nx+1,ny,1,4,c);R(nx+1,ny,2,1,c);R(nx,ny+3,2,2,c)}}
function person(x,y,o){const s=o.moving?((o.walk*7|0)%2):0;x=Math.round(x);y=Math.round(y);
 const k=o.kind||'human',bot=k=='robot',hs=o.style,hc=o.hair||'#222',gl=o.glow||'#4ff3ff',sh=bot?(o.shell||'#c8d0dc'):o.shirt;
 if(o.spr!=null&&atlOK)sprPerson(o,x,y);else if(k=='alien')alienBody(o,x,y,s);else{
 Rf(x-3-T,y-T,7,1+T,'rgba(0,0,0,.32)');Rf(x-2,y,5,T,'rgba(0,0,0,.25)');
 const lc=bot?MDK:o.pants;R(x-2,y-4,2,4-s,lc);R(x+1,y-4,2,3+s,lc);R(x-2,y-1,2,1,bot?'#2a3040':'#111');R(x+1,y-1,2,1,bot?'#2a3040':'#111');
 if(!bot){if(hs=='afro')R(x-4,y-16,8,6,hc);if(hs=='big'){R(x-4,y-16,8,5,hc);R(x-4,y-11,2,3,hc);R(x+2,y-11,2,3,hc)}}
 R(x-3,y-9,6,5,sh);R(x-4,y-9,1,4,bot?MET:sh);R(x+3,y-9,1,4,k=='human'?sh:MET);R(x-4,y-5,1,1,bot?MET:o.skin);R(x+3,y-5,1,1,k=='human'?o.skin:MET);
 Rf(x-3,y-9,6,T,'rgba(255,255,255,.28)');Rf(x+2+T,y-9,T*2,5,'rgba(0,0,0,.28)');Rf(x-3,y-5-T,6,T,'rgba(0,0,0,.3)');Rf(x-2,y-4,T,4-s,'rgba(255,255,255,.12)');
 if(bot){R(x-3,y-7,6,1,MDK);R(x-1,y-9,2,1,gl)}
 if(bot){R(x-2,y-13,4,4,sh);R(x-2,y-12,4,1,'#0a0a14');R(x-1+((tP*2+x)%2|0),y-12,2,1,gl);R(x-2,y-10,4,1,MDK)}
 else{R(x-2,y-13,4,4,o.skin);R(x-1,y-12,1,1,'#111');if(k=='cyborg'){R(x,y-13,2,4,MET);R(x+1,y-12,1,1,'#ff3a3a')}else R(x+1,y-12,1,1,'#111');if(o.implant)R(x-2,y-11,1,1,gl)}
 Rf(x-2,y-13,4,T,'rgba(255,255,255,.3)');Rf(x+2-T,y-13,T,4,'rgba(0,0,0,.22)');if(!bot){Rf(x-1+T,y-12,T,T,'#fff');if(k!='cyborg')Rf(x+1+T,y-12,T,T,'#fff')}else{Rf(x-2,y-12-T,4,T,gl+'55')}
 switch(hs){
  case'visor':if(!bot)R(x-2,y-14,4,1,hc);R(x-3,y-12,6,1,'#ff4fd8');break;
  case'afro':if(bot){R(x-3,y-15,6,2,'#d8dee8');R(x-2,y-16,4,1,'#d8dee8')}break;
  case'hat':R(x-4,y-14,8,1,'#7a4a22');R(x-2,y-16,4,2,'#7a4a22');break;
  case'dome':R(x-3,y-16,6,3,'rgba(140,230,255,.45)');R(x-3,y-14,6,1,'#9fefff');if(!bot)R(x-1,y-15,2,1,hc);break;
  case'dread':{const c=bot?MET:hc;R(x-3,y-14,6,2,c);R(x-3,y-12,1,5,c);R(x+2,y-12,1,5,c);R(x-2,y-15,1,1,'#5dff9a');R(x+1,y-15,1,1,'#ffb24f')}break;
  case'antennae':R(x-2,y-16,1,3,MET);R(x+1,y-16,1,3,MET);R(x-2,y-17,1,1,'#ff4fd8');R(x+1,y-17,1,1,'#ff4fd8');break;
  case'mohawk':if(!bot)R(x-2,y-14,4,1,hc);R(x-1,y-17,2,4,(tP*3|0)%2?'#c6ff4f':'#7fff3a');break;
  case'big':if(bot){R(x-3,y-15,6,2,gl)}break;
  case'horns':if(!bot){R(x-3,y-14,6,2,hc);R(x-3,y-12,1,4,hc);R(x+2,y-12,1,4,hc)}R(x-3,y-16,1,2,'#e8e8e8');R(x+2,y-16,1,2,'#e8e8e8');break;
  case'halo':if(!bot)R(x-2,y-14,4,1,hc);R(x-3,y-17+((tP*2|0)%2),6,1,'#c6ff4f');break;
  case'cap':R(x-2,y-14,4,1,'#ff4f6a');R(x+2,y-13,2,1,'#ff4f6a');R(x-3,y-12,1,2,'#333');R(x+2,y-12,1,2,'#333');break;
  case'long':if(!bot){R(x-3,y-14,6,2,hc);R(x-3,y-12,1,4,hc);R(x+2,y-12,1,4,hc)}break;
  default:if(!bot)R(x-2,y-14,4,1,hc);if(bot){R(x,y-15,1,2,MET);R(x,y-16,1,1,gl)}}
 if(o.stache)R(x-1,y-11,3,1,hc);
 if(o.apron)R(x-2,y-8,4,4,'#e8f4ff');
 if(o.arm)R(x+3,y-10-((tP*8|0)%2),2,1,k=='human'?o.skin:MET);
 }
 const tp=o.f&&o.f.id=='cas';
 if(o.st=='dig'&&(tP*2.5+x*.37)%1<.55)media(tp,x-3,y-9,o.g.c);
 if(o.carry==1)media(tp,x+4,y-6,o.g.c);
 else if(o.carry==2){media(tp,x+6,y-8,o.g.c);shopBag(x+3,y-8)}
 if(o.cup){R(x-6,y-8,2,3,'#e8f4ff');R(x-6,y-8,2,1,'#4ff3ff')}else if(o.can){R(x-6,y-8,2,3,bot?'#4ff3ff':'#ff4f6a');R(x-6,y-7,2,1,'#fff')}}
function drone(c){const x=Math.round(c.x),y=Math.round(c.y)-14+Math.round(Math.sin(tP*6)),b=(tP*12|0)%2;
 R(x-3,Math.round(c.y),6,1,'rgba(0,0,0,.35)');if(c.carry==3){R(x-3,y+3,6,5,'#b98a52');R(x-3,y+5,6,1,'#8a6238');R(x,y+2,1,1,MET)}
 R(x-4,y,8,3,'#5a6478');R(x-2,y+1,4,1,'#4ff3ff');R(x-6,y-1,4,1,b?'#ddd':'#888');R(x+2,y-1,4,1,b?'#888':'#ddd');R(x-5,y,1,1,MET);R(x+4,y,1,1,MET);R(x-1,y+1,1,1,(tP*4|0)%2?'#ff3a3a':'#5a6478')}
function bubble(c){if(c.hide||c.del)return;const x=Math.round(c.x)-4,y=Math.round(c.y)-28;
 if(c.reg&&!(c.bub&&c.bt>0)){R(x+3,y+4,3,1,'#ffe24f');R(x+4,y+3,1,3,'#ffe24f')}
 if(!c.bub||c.bt<=0)return;
 if(c.bub=='ask'){const bl=(tP*4|0)%2;R(x-1,y-1,10,10,bl?'#ffe24f':'#ffb24f');R(x+3,y+9,2,1,bl?'#ffe24f':'#ffb24f');glyph('?',x+3,y+1,'#1a1a1a');return}
 if(c.bub=='want'){R(x-1,y,11,8,'#e8f4ff');R(x+3,y+8,2,1,'#e8f4ff');R(x,y+2,5,5,'#111');R(x+1,y+3,3,3,c.g.c);R(x+2,y+4,1,1,'#fff');glyph('?',x+6,y+1,'#333');return}
 R(x,y,8,8,'#e8f4ff');R(x+3,y+8,2,1,'#e8f4ff');glyph(c.bub,x+2,y+1,c.bub=='h'?'#e0306a':c.bub=='!'||c.bub=='x'?'#e0302a':'#1f9d3a')}
function crate(i){const p=st.lay.crate[i],id=st.slots[i],g=id&&GI[id],u=id?st.stock[id]||0:0,n=Math.min(7,Math.ceil(u/12));
 for(let j=0;j<n;j++)R(p.x+2+j*2.3,p.y-6+(j%2),2,7,j%2?g.c:'#111');
 Rf(p.x+1,p.y+10,20,1,'rgba(0,0,0,.35)');for(let j=0;j<n;j++)Rf(p.x+2+j*2.3,p.y-6+(j%2),T,7,'rgba(255,255,255,.22)');
 R(p.x,p.y,20,10,'#2a3446');R(p.x,p.y,20,1,'#7a8aa0');Rf(p.x+1,p.y+1,18,T,'rgba(255,255,255,.18)');Rf(p.x+1,p.y+8+T,18,T*2,'rgba(0,0,0,.3)');Rf(p.x,p.y+T*2,T,10-T*2,'rgba(255,255,255,.1)');R(p.x,p.y+9,20,1,g?g.c:'#3a4458');R(p.x,p.y,1,10,'#3a4458');R(p.x+19,p.y,1,10,'#3a4458');R(p.x+6,p.y+3,8,3,g?g.c:'#555');R(p.x+7,p.y+4,6,1,'rgba(255,255,255,.4)');
 if(g&&u<=0&&Math.sin(tP*8)>0){R(p.x+1,p.y-7,18,6,'#e0302a');R(p.x+3,p.y-5,14,2,'#fff')}}
function booth(x,y){const occ=cust.some(c=>c.st=='booth');
 Rf(x,y+29,14,1,'rgba(0,0,0,.35)');R(x,y+25,14,5,'#2a3446');R(x,y+25,14,1,'#7a8aa0');R(x+1,y+2,12,23,'#1c2232');R(x+2,y,10,2,'#2a3446');R(x+3,y-1,8,1,'#2a3446');Rf(x+3,y-1,8,T,'#9aa6b8');
 if(occ){const b=(tP*6|0)%2;R(x+5,y+12+b,4,13-b,'#3a3a5a');R(x+5,y+8+b,4,4,'#c68642');R(x+4,y+8+b,6,1,'#ff4fd8');R(x+4,y+9+b,1,2,'#ff4fd8');R(x+9,y+9+b,1,2,'#ff4fd8')}
 Rf(x+2+T,y+3,10-T*2,21,'rgba(120,220,255,.22)');Rf(x+2+T,y+3,T,21,'rgba(255,255,255,.4)');Rf(x+4,y+3,1,21,'rgba(255,255,255,.12)');
 R(x+1,y+22,12,1,occ?'#ff4fd8':'#4ff3ff');Rf(x+5.5,y+26.5,3,1,occ?'#ff4fd8':'#4ff3ff')}

function arcade(x,y){const pl=cust.some(c=>c.st=='arc');if(spr('arcade1',x,y-3)){if(pl)Rf(x+3,y+3,8,4,['rgba(80,220,255,.75)','rgba(255,80,220,.75)','rgba(200,255,80,.75)'][(tP*8|0)%3]);return}R(x,y,14,24,'#141824');R(x,y,14,3,'#ff4fd8');R(x+2,y+5,10,8,pl?['#3df','#f3d','#cf4','#fa4'][(tP*8|0)%4]:'#102030');if(pl){R(x+3+((tP*5|0)%7),y+8,2,2,'#fff')}R(x+1,y+15,12,3,'#3a4458');R(x+3,y+15,2,1,'#ff4f6a');R(x+9,y+15,2,1,'#4ff3ff');R(x+4,y+19,6,2,'#2a3446');R(x+5,y+19,4,1,'#c6ff4f')}
function vend(x,y){if(spr('vendR',x,y+3))return;R(x,y,14,24,'#2a4a7a');R(x+1,y+1,12,2,'#9fefff');R(x+2,y+4,7,13,'rgba(150,230,255,.35)');for(let r=0;r<4;r++)for(let c=0;c<3;c++)R(x+3+c*2,y+5+r*3,1,2,['#4ff3ff','#ff4f6a','#c6ff4f','#ffb24f'][r]);R(x+10,y+4,3,9,'#141824');R(x+11,y+6,1,2,(tP*2|0)%2?'#c6ff4f':'#3a5a2a');R(x,y+17,14,1,'#4ff3ff');R(x+2,y+19,10,3,'#111')}
function coffee(x,y){const busy=cust.some(c=>c.st=='coffee');person(x+13,y+10,{kind:'robot',style:'',shell:'#c8d0dc',glow:'#ffb24f',apron:1,arm:busy});
 R(x-1,y+5,28,2,'#c8d0dc');R(x,y+7,26,9,'#2a3446');R(x,y+14,26,1,'#ffb24f');R(x+3,y-2,5,7,'#7a8aa0');R(x+4,y-3,3,1,'#c8d0dc');R(x+5,y,1,3,'#ffb24f');R(x+19,y+2,2,3,'#e8f4ff');R(x+22,y+2,2,3,'#e8f4ff');R(x+10,y+9,5,4,'#e8f4ff');R(x+15,y+10,1,2,'#e8f4ff');
 if(busy||(tP*2|0)%3==0)R(x+5,y-5-((tP*4|0)%3),1,1,'rgba(255,255,255,.8)')}
const CHAIRC=['#ff4fd8','#4ff3ff','#c6ff4f','#ffb24f','#b48cff'],hov=i=>Math.round(Math.sin(tP*2+i)*.6);
const meSeat=i=>walkOn&&scene=='in'&&pl.seat===i,freeChair=j=>!cust.some(o=>o.bean===j)&&!meSeat(j);
const sitter=i=>meSeat(i)?{me:1,kind:'human',pants:'#2a3446',x:pl.x,y:pl.y}:cust.find(o=>o.bean===i&&o.st=='bean'&&!o.hide);
function beanBack(i){const b=st.lay.bean[i],c=CHAIRC[i%5],h=hov(i);R(b.x+1,b.y-6+h,10,7,'#2a2440');R(b.x+2,b.y-5+h,8,5,c);Rf(b.x+2,b.y-5+h,8,T,'rgba(255,255,255,.35)');Rf(b.x+2,b.y-1+h,8,T,'rgba(0,0,0,.25)')}
function bean(i){const b=st.lay.bean[i],c=CHAIRC[i%5],h=hov(i),o=sitter(i);
 Rf(b.x+1,b.y+7,10,1,'rgba(0,0,0,.35)');Rf(b.x+3,b.y+5+h,6,T,'rgba(79,243,255,.9)');
 R(b.x,b.y+1+h,12,4,'#3a3458');R(b.x+1,b.y+1+h,10,1,c);Rf(b.x+1,b.y+1+h,10,T,'rgba(255,255,255,.35)');R(b.x-1,b.y-1+h,2,5,'#3a3458');R(b.x+11,b.y-1+h,2,5,'#3a3458');Rf(b.x-1,b.y-1+h,2,T,c);Rf(b.x+11,b.y-1+h,2,T,c);
 if(o){const x=b.x+6,y=b.y+4+h,pc=o.kind=='robot'?MDK:o.kind=='alien'?'#a8ff9a':(o.pants||'#2a3446');R(x-3,y,2,2,pc);R(x+1,y,2,2,pc);R(x-3,y+2,2,1,'#111');R(x+1,y+2,2,1,'#111');
  if(smokes(o)){Rf(x+2,y-6,3,T*2,'#f4f1e8');Rf(x+5,y-6,T*2,T*2,(tP*5+i|0)%2?'#ff8a3d':'#ffd27a')}}}
function seated(c){const b=st.lay.bean[c.bean],h=hov(c.bean);cx.save();cx.beginPath();cx.rect(0,0,256,b.y+2+h);cx.clip();person(b.x+6,b.y+8+h,{...c,style:c.style||(c.g&&c.g.hair),moving:false,face:0});cx.restore()}
const smokes=o=>!o.me&&((o.x*7+o.y*3)|0)%10<7;
let lpuffs=[];
function tvWall(){const x=196,y=71;R(x+10,y-3,2,3,'#555');R(x,y,24,15,'#111');R(x+1,y+1,22,12,`hsl(${(tP*25)%360},70%,25%)`);
 for(let k=0;k<6;k++){const hh=2+Math.abs(Math.sin(tP*6+k*1.3))*6;Rf(x+2+k*1.5,y+13-hh,1,hh,`hsl(${(k*50+tP*80)%360},100%,60%)`)}
 const b=Math.abs(Math.sin(tP*5))>.5?1:0;R(x+15,y+4-b,2,2,'#ffd27a');R(x+14,y+6-b,4,4,'#ff4fd8');R(x+13+(b?0:4),y+6-b,1,3,'#ffd27a');R(x+14,y+10-b,1,3,'#ffd27a');R(x+17,y+10-b,1,3,'#ffd27a');
 Rf(x+1,y+1,22,T,'rgba(255,255,255,.2)');cx.font='2px "Press Start 2P",monospace';cx.textAlign='left';cx.textBaseline='middle';cx.fillStyle='#fff';const t='NOW PLAYING  \u266a  '+(st.slots.filter(Boolean).map(id=>GI[id].n).join('  \u266a  ')||'GROOVE TV');cx.save();cx.beginPath();cx.rect(x+1,y+13,22,2);cx.clip();cx.fillText(t,x+23-((tP*8)%(t.length*2+22)),y+14);cx.restore();R(x,y+13,24,T,'#333')}
const OWN={kind:'cyborg',style:'visor',hair:'#5a3a1e',skin:'#f1c27d',shirt:'#ff8a3d',pants:'#2a3446',stache:1,spr:0,me:1};
const CLK=[{kind:'robot',style:'',shell:'#7fa8c9',glow:'#4ff3ff'},{kind:'robot',style:'antennae',shell:'#e0c060',glow:'#ff4fd8'},{kind:'robot',style:'',shell:'#8ac0a0',glow:'#c6ff4f'}];
const SKY=[[0,[120,200,255]],[.55,[90,150,230]],[.8,[255,110,170]],[1,[20,16,60]]];
function sky(f){for(let i=1;i<SKY.length;i++)if(f<=SKY[i][0]){const a=SKY[i-1],b=SKY[i],t=(f-a[0])/(b[0]-a[0]);return`rgb(${a[1].map((v,j)=>Math.round(v+(b[1][j]-v)*t)).join(',')})`}return'rgb(20,16,60)'}
const HOUSE=['#5a2a24','#3a2a22','#6a3a2a','#2a3446','#e8dcc0','#7a4a3a','#24343a','#8a5a3a'];
const rainy=()=>!!st&&((st.m*7+3)%4==0);
function canalView(x,y,w,h,f,forceRain){const s=h/60,vw=Math.ceil(w/s),night=f>.72,dusk=f>.6;cx.save();cx.beginPath();cx.rect(x,y,w,h);cx.clip();cx.translate(x,y);cx.scale(s,s);
 R(0,0,vw,44,sky(f));if(night)for(let i=0;i<8;i++)R((i*23)%vw,(i*7)%14+2,1,1,'#fff');
 const off=-((st?st.m:0)%5);
 for(let i=0,hx=off;hx<vw;i++){const hw=9+(i*7)%4,hh=20+(i*13)%11,top=40-hh,c=HOUSE[(i*5)%HOUSE.length],light=c=='#e8dcc0',g=i%3;
  R(hx,top,hw,hh,c);
  if(g==0){R(hx+1,top-2,hw-2,2,c);R(hx+3,top-4,hw-6,2,c)}else if(g==1){R(hx+2,top-3,hw-4,3,c);R(hx+3,top-5,hw-6,2,c);R(hx+2,top-3,1,1,'#e8dcc0');R(hx+hw-3,top-3,1,1,'#e8dcc0')}else for(let k=1;k<=hw/2;k++)R(hx+k,top-k,hw-2*k,1,c);
  R(hx+(hw>>1),top-(g==2?(hw>>1):g==1?5:4)-1,1,2,'#1a1a1a');
  const fr=light?'#7a6a5a':'#e8e4dc';for(let wy=top+3;wy<35;wy+=6)for(let wx=hx+1;wx<hx+hw-3;wx+=4){R(wx,wy,3,1,fr);R(wx,wy+1,3,3,night?((wx*3+wy+i)%3?'#ffd27a':'#2a2a3a'):dusk?'#e8a0b0':'#8fb8d0');R(wx+1,wy+1,1,3,fr)}
  R(hx+(hw>>1)-1,36,3,4,'#2a1a14');if(i%4==2)R(hx,top+hh-7,hw,1,night?'#ff4fd8':'#b05aa8');if(i%5==3)R(hx+1,top-1,hw-2,1,'#2a3a6a');
  hx+=hw}
 for(let tx=8;tx<vw;tx+=26){R(tx+3,32,2,8,'#3a2a20');R(tx,25,8,8,'#2f5a3a');R(tx+1,23,6,2,'#3a6a44')}
 R(0,40,vw,4,'#5a5a62');R(0,40,vw,1,'#7a7a82');for(let bx=4;bx<vw;bx+=13){R(bx,41,2,2,'#1a1a1a');R(bx+4,41,2,2,'#1a1a1a');R(bx+1,40,4,1,['#c83a3a','#3a5a9a','#1a1a1a'][bx%3])}
 R(0,44,vw,16,night?'#0e1630':dusk?'#3a2a50':'#2a4a5a');
 for(let i=0,hx=off;hx<vw;i++){const hw=9+(i*7)%4;R(hx,45,hw,7,HOUSE[(i*5)%HOUSE.length]+'44');hx+=hw}
 if(night)for(let i=0;i<10;i++)R((i*17+3)%vw,47+(i%3)*3,2,1,i%3?'rgba(255,210,122,.6)':'rgba(255,79,216,.5)');
 for(let i=0;i<12;i++)R(((i*19+tP*6)%(vw+10))-5,46+(i*5)%13,4,1,'rgba(255,255,255,.15)');
 for(const m of walkers){const mx=Math.round(m.p*(vw+20)-10);if(m.k=='bike'){R(mx-3,38,2,2,'#1a1a1a');R(mx+1,38,2,2,'#1a1a1a');R(mx-2,37,4,1,'#555');R(mx-1,33,2,4,m.c);R(mx-1,31,2,2,m.s)}else{R(mx-6,50,12,2,'#e8e4dc');R(mx-5,52,10,1,m.glow?'#4ff3ff':'#3a3a42');R(mx-3,48,6,2,m.c);R(mx+(m.d>0?5:-6),49,1,1,'#ffd27a')}}
 if(forceRain||rainy())for(let i=0;i<24;i++)R((i*13+tP*8)%vw,((i*29+tP*90)%60),1,3,'rgba(180,210,255,.45)');
 cx.restore()}
function walk(dt){if((walkT-=dt)<=0){walkT=1+Math.random()*2.2;const d=Math.random()<.5?1:-1,k=Math.random()<.62?'bike':'boat';walkers.push({k,d,p:d>0?0:1,v:k=='bike'?.07+Math.random()*.06:.025+Math.random()*.02,c:pick(['#ff4fd8','#4ff3ff','#ffb24f','#e8e4dc','#c6ff4f','#ff8a3d']),s:pick(SK),glow:Math.random()<.5})}
 for(const w of walkers)w.p+=w.d*w.v*dt;walkers=walkers.filter(w=>w.p>=0&&w.p<=1)}
const DRAW={crate:o=>crate(o.i),booth:o=>booth(o.x,o.y),arcade:o=>arcade(o.x,o.y),vend:o=>vend(o.x,o.y),coffee:o=>coffee(o.x,o.y),bean:o=>bean(o.i)};
const ERA=[{w:'#1c2a3a',l:'#3a5068',n:'#4ff3ff',f:['#2a3446','#222a3a']},{w:'#2a1038',l:'#5a1e70',n:'#ff4fd8',f:['#2a1838','#22122e']},{w:'#101830',l:'#1e3a6a',n:'#5a8cff',f:['#141e36','#101830']},{w:'#07070f',l:'#1a1a3a',n:'#c6ff4f',f:['#0e0e1a','#141428']}];
function draw(){
 const y=yF(),[e,E]=decorPick(y),u=st.up,f=party?.93:st.mt/MONTH;
 R(0,0,256,70,E.w);
 if(e==0)for(let x=0;x<256;x+=16){R(x,0,1,70,E.l);R(x+8,0,1,70,'#24344a');R(x+3,6,1,1,E.l);R(x+3,62,1,1,E.l)}
 else if(e==1)for(let yy=4;yy<70;yy+=10){R(0,yy,256,1,E.l);for(let x=(yy*7)%20;x<256;x+=40)R(x,yy,3,1,E.n)}
 else if(e==2){for(let x=0;x<256;x+=12)R(x,0,1,70,E.l);for(let yy=0;yy<70;yy+=12)R(0,yy,256,1,E.l);for(let i=0;i<12;i++)if((tP*2+i)%5<1)R((i*67)%252,(i*29)%64,2,2,E.n)}
 else for(let i=0;i<30;i++){const x=(i*61)%250,yy=(i*37)%64,c=i%2?'#ff4fd8':'#4ff3ff';R(x,yy,8,1,E.l);R(x+8,yy,1,5,E.l);if(i%5==0)R(x+8,yy+5,1,1,c)}
 R(0,70,256,18,'#141824');for(let x=0;x<256;x+=14){R(x,74,8,1,'#232a3a');R(x,77,8,1,'#232a3a');R(x,80,8,1,'#232a3a')}R(0,70,256,1,E.n);R(0,87,256,1,'#2a3446');
 for(let x=0;x<256;x+=8)for(let yy=88;yy<144;yy+=8)R(x,yy,8,8,E.f[((x+yy)/8)%2]);
 for(let x=0;x<256;x+=16)R(x,88,1,56,'rgba(79,243,255,.08)');for(let yy=96;yy<144;yy+=16)R(0,yy,256,1,'rgba(79,243,255,.08)');
 {const g=cx.createLinearGradient(0,88,0,144);g.addColorStop(0,'rgba(255,255,255,.07)');g.addColorStop(.35,'rgba(255,255,255,0)');g.addColorStop(1,'rgba(0,0,0,.25)');cx.fillStyle=g;cx.fillRect(0,88,256,56)}
 drawDanceFloor();
 R(68,3,124,15,'#05060c');R(68,3,124,1,E.n);R(68,17,124,1,E.n);R(68,3,1,15,E.n);R(191,3,1,15,E.n);
 cx.font='8px "Press Start 2P",monospace';cx.textAlign='center';cx.textBaseline='middle';
 const flick=u.neon&&Math.sin(tP*23)<-.97;cx.shadowColor=u.neon?'#ff4fd8':E.n;cx.shadowBlur=flick?0:5*SC;cx.fillStyle=u.neon?'#ffd1f4':'#c8f8ff';cx.fillText(st.name.toUpperCase(),130,11);cx.shadowBlur=0;
 const pc=['#ff4fd8','#4ff3ff','#c6ff4f','#ffb24f','#b48cff'],np=u.posters?5:1;
 for(let i=0;i<np;i++){const x=u.posters?74+i*23:160,yy=22,c=pc[i];R(x,yy,16,22,'rgba(10,14,30,.85)');R(x,yy,16,1,c);R(x,yy+21,16,1,c);R(x,yy,1,22,c);R(x+15,yy,1,22,c);const b=(tP*2+i)%2|0;R(x+5,yy+4+b,6,6,c);R(x+7,yy+6+b,2,2,'#05060c');R(x+3,yy+14,10,1,c);R(x+3,yy+17,7,1,'rgba(255,255,255,.4)')}
 R(70,58,122,2,E.n);R(70,60,122,1,'rgba(79,243,255,.25)');recordWall(u);
 R(2,9,60,61,'#2a3446');R(4,11,56,57,'#c8d0dc');canalView(5,12,54,55,f);R(31,12,2,55,'#c8d0dc');R(5,37,54,2,'#c8d0dc');R(5,12,54,1,'rgba(255,255,255,.35)');if((tP*1.3|0)%7)spr('signOpen',17,44);
 R(1,67,62,3,'#c8d0dc');[[8,'#ff4f6a'],[12,'#ffb24f'],[16,'#ffe24f'],[20,'#ff4f6a'],[44,'#ff8a3d'],[48,'#ff4f6a'],[52,'#ffe24f']].forEach(([px,c])=>{R(px,63,1,4,'#3a8a4a');R(px-1,61,3,2,c)});R(6,66,18,1,'#7a4a3a');R(42,66,13,1,'#7a4a3a');
 if(u.video){const b=Math.sin(tP*6),gx=32+Math.round(Math.sin(tP*1.5)*3);R(24,46,20,2,'#3a4458');R(30,45,8,1,'#4ff3ff');cx.fillStyle='rgba(79,243,255,.12)';cx.beginPath();cx.moveTo(30,45);cx.lineTo(18,14);cx.lineTo(50,14);cx.lineTo(38,45);cx.fill();
  const hc=(tP*10|0)%9?'rgba(120,240,255,.85)':'rgba(255,120,240,.85)';R(gx-2,18,4,4,hc);R(gx-3,22,6,9,hc);R(gx-5+(b>0?0:1),22+(b>0?-2:0),2,6,hc);R(gx+3-(b>0?1:0),22+(b>0?0:-2),2,6,hc);R(gx-3,31,2,9,hc);R(gx+1,31,2,9,hc);for(let yy=16;yy<42;yy+=3)R(gx-6,yy,12,1,'rgba(5,6,12,.35)')}
 if(u.cass)tapeWall(E);
 if(u.lava)tvWall();
 if(u.fish)drawTank(194,42);
 if(u.stereo)for(const x of [64,190]){const p=Math.abs(Math.sin(tP*8))*2|0;R(x,24,7,13,'#141824');R(x+1,26-p/2,5,4+p/2,'#3a4458');R(x+2,27,3,2,E.n);R(x+1,31,5,4,'#3a4458');R(x+2,32,3,2,E.n)}
 R(222,26,32,62,'#2a3446');canalView(225,29,26,38,f);
 R(228,32,2,12,'rgba(255,255,255,.3)');R(231,32,1,8,'rgba(255,255,255,.3)');R(225,67,26,19,'#1c2232');R(237,67,1,19,'#4ff3ff');R(225,67,26,1,'#4ff3ff');
 if(u.neon){const a=tP*3,rx=Math.round(Math.abs(Math.cos(a))*6)+1;R(238-rx,44,rx*2,10,'rgba(255,79,216,.55)');R(238-Math.max(1,rx/3|0),47,Math.max(2,(rx/3|0)*2),4,'#4ff3ff')}
 if(u.disco){R(204,0,9,4,'#3a4458');R(207,4,3,2,'#c8d0dc');const hot2=pop(GI.disco,y)>.5;cx.lineWidth=1;for(let i=0;i<4;i++){const ang=Math.sin(tP*(1+i*.3)+i*1.7);cx.strokeStyle=['rgba(255,79,216,.45)','rgba(198,255,79,.45)','rgba(79,243,255,.45)','rgba(255,178,79,.45)'][i];cx.beginPath();cx.moveTo(208.5,6);cx.lineTo(208+ang*150,144);cx.stroke()}if(hot2)for(let i=0;i<10;i++){const x=(i*41+tP*40)%256,yy=(i*53)%60+88;R(x,yy,1,1,i%2?'#ff4fd8':'#c6ff4f')}}
 const items=[],h=queue[0],paying=h&&h.st=='pay',pr=paying?serveT/serveDur():0,th=things();
 for(const o of th)items.push({b:o.y+o.h,f:()=>DRAW[o.k](o)});
 items.push({b:107,f:()=>{if(!walkOn)person(26,93,OWN);for(let i=0;i<st.staff.clerk;i++)person(36+i*8,96,CLK[i]);
  R(4,90,58,3,'#c8d0dc');R(4,93,58,14,'#1c2232');spr('plant1',3,82);R(4,104,58,1,E.n);for(let x=10;x<62;x+=12)R(x,95,6,1,'#2a3446');
  R(9,81,12,9,'rgba(79,243,255,.25)');R(9,81,12,1,'#4ff3ff');R(14,88,2,2,'#7a8aa0');R(10,83,10,1,paying&&(tP*6|0)%2?'#c6ff4f':'#4ff3ff');R(10,85,6,1,'#4ff3ff');
  if(paying&&pr>.85){R(18,86,2,2,'#c6ff4f');R(9,89,12,1,'#c6ff4f')}

  if(u.lava&&0){R(56,88,5,2,'#3a4458');R(56,82,5,6,'rgba(180,140,255,.35)');const a=tP*9;R(58,85,1,1,'#fff');R(58+Math.round(Math.cos(a)*2),85+Math.round(Math.sin(a)*2),1,1,'#ff4fd8')}}});
 items.push({b:107.5,f:()=>{if(paying&&atReg())bagging(h,pr)}});
 if(walkOn&&pl.seat!=null&&st.lay.bean[pl.seat]){const b=st.lay.bean[pl.seat];items.push({b:b.y+5,f:()=>{const h=hov(pl.seat);cx.save();cx.beginPath();cx.rect(0,0,256,b.y+2+h);cx.clip();person(b.x+6,b.y+8+h,{...OWN,moving:false,face:0});cx.restore()}})}
 else if(walkOn)items.push({b:pl.y,f:()=>hero(pl.x,pl.y<99?pl.y-3:pl.y,pl.moving?pl.face:0)});
 if(st.staff.dj){items.push({b:120,f:()=>foxDJ(44,121)},{b:128,f:djBooth})}
 if(RD('feeder'))items.push({b:139,f:feederBot});
 if(robber)items.push({b:robber.y,f:drawRobber});
 petInit();items.push({b:BOWL.dog.y+2,f:bowls});for(const p of pets)items.push({b:p.y,f:()=>drawPet(p)});
 if(u.lava)st.lay.bean.forEach((b,i)=>items.push({b:b.y-.5,f:()=>beanBack(i)}));
 for(const c of cust)if(!c.hide)items.push({b:c.y,f:()=>c.del?drone(c):c.st=='bean'&&c.bean>=0?seated(c):c.st=='dance'?(d=>person(c.x+d.dx,c.y+d.dy,{...c,style:c.style||c.g.hair,moving:d.moving,walk:d.walk,face:d.face}))(dancePose(tP,c.x*.37+c.y)):person(c.x,c.y-(c.st=='bean'?1-hov(c.bean):0),{...c,style:c.style||c.g.hair,moving:c.st=='bean'?false:c.moving,face:c.st=='bean'?0:undefined})});
 items.sort((a,b)=>a.b-b.b).forEach(i=>i.f());
 lights(E,u,f);partyFX(E);
 if(f>.8&&!arranging)R(0,0,256,144,`rgba(10,5,40,${((f-.8)/.2*.25).toFixed(3)})`);
 if(arranging){R(0,0,256,144,'rgba(0,0,0,.25)');for(const o of th){const s=sel&&sel.k==o.k&&sel.i===o.i,c=s?((tP*4|0)%2?'#fff':'#ff4fd8'):'#4ff3ff',top=o.k=='crate'?o.y-7:o.y,hh=o.y+o.h-top;R(o.x-1,top-1,o.w+2,1,c);R(o.x-1,top+hh,o.w+2,1,c);R(o.x-1,top,1,hh,c);R(o.x+o.w,top,1,hh,c)}}
 for(const c of cust)bubble(c);
 for(const q of lpuffs){cx.fillStyle=`rgba(${q.c},${(q.life/3*.35).toFixed(3)})`;cx.beginPath();cx.arc(q.x,q.y,q.r,0,7);cx.fill()}
 for(const p of parts)glyph('n',p.x|0,p.y|0,p.c);
 for(const fl of floats)if(!fl.out)txt(fl.t,fl.x-fl.t.length*2,fl.y|0,fl.c)}
function anim(dt){
 if(paused||modal||arranging)return;
 if(st.up.lava)st.lay.bean.forEach((b,i)=>{const o=sitter(i);if(o&&smokes(o)&&Math.random()<dt*2.2)lpuffs.push({x:b.x+11,y:b.y-3,vx:(Math.random()-.4)*4,life:3,r:.8,c:Math.random()<.5?'200,230,200':'215,215,225'})});
 for(const q of lpuffs){q.life-=dt;q.y-=5*dt;q.x+=q.vx*dt;q.r+=dt*1.7}lpuffs=lpuffs.filter(q=>q.life>0);
 if((st.up.stereo||st.staff.dj)&&(noteT+=dt)>.7){noteT=0;parts.push({...(st.staff.dj&&(!st.up.stereo||Math.random()<.6)?{x:44+(Math.random()-.5)*10,y:104}:{x:st.up.stereo?pick([67,193]):50,y:22}),vx:(Math.random()-.5)*8,life:2,c:pick(['#4ff3ff','#ff4fd8','#c6ff4f'])})}
 if(st.up.booth&&cust.some(c=>c.st=='booth')&&Math.random()<dt*1.5)parts.push({x:st.lay.booth.x+10,y:st.lay.booth.y,vx:(Math.random()-.5)*6,life:1.5,c:'#ff4fd8'});
 for(const p of parts){p.y-=10*dt;p.x+=p.vx*dt;p.life-=dt}parts=parts.filter(p=>p.life>0);
 walk(dt)}
cv.style.cursor='pointer';
cv.addEventListener('click',e=>{const r=cv.getBoundingClientRect(),px=(e.clientX-r.left)/r.width*256,py=(e.clientY-r.top)/r.height*144;
 if(scene=='out')return streetClick(px,py);
 if(scene=='casino')return casinoClick(px,py);
 if(scene=='hboat')return hbClick(px,py);
 if(arranging){const t=things().sort((a,b)=>(b.y+b.h)-(a.y+a.h)).find(o=>px>=o.x-1&&px<=o.x+o.w+1&&py>=o.y-(o.k=='crate'?8:1)&&py<=o.y+o.h+1);
  if(t){sel=sel&&sel.k==t.k&&sel.i===t.i?null:t;return tipUI()}
  if(!sel)return;
  const w=sel.w,h=sel.h,nx=Math.max(64,Math.min(221-w,Math.round((px-w/2)/2)*2)),ny=Math.max(96-h,Math.min(143-h,Math.round((py-h/2)/2)*2)),o={x:nx,y:ny,w,h};
  if(blocked(o,sel)){toast("Something's in the way there.",1);return}
  const pos={x:nx,y:ny};if(sel.k=='crate')st.lay.crate[sel.i]=pos;else if(sel.k=='bean')st.lay.bean[sel.i]=pos;else st.lay[sel.k]=pos;sel=null;return tipUI()}
 const qa=cust.find(c=>c.st=='ask'&&Math.abs(c.x-px)<8&&py>c.y-32&&py<c.y+3);if(qa)return openQ(qa);
 const pt=pets.find(p=>Math.abs(p.x-px)<7&&py>p.y-12&&py<p.y+3);if(pt)return openPet(pt.k);
 if(walkOn&&walkClick(px,py))return;
 const c=cust.filter(c=>!c.hide).find(c=>Math.abs(c.x-px)<6&&py>c.y-18&&py<c.y+2);
 if(c){st.flags.tap=1;if(c.del)return toast('Delivery drone dropping off a crate.',1);const r=c.reg&&REGS.find(x=>x.id==c.reg);return toast(`${r?r.n+' (regular)':{robot:'Robot',cyborg:'Cyborg',human:'Human',alien:'Alien'}[c.kind]||'Shopper'}: ${c.g.n} fan looking for ${c.f.n}${c.alb>=0?`, buying ${albT(c.alb)}`:''}. ${STATUS[c.st]||''}`,1)}
 if(px>4&&px<62&&py>80&&py<107)return toast(`That's you at the register.${queue.length?` ${queue.length} in line.`:''}`,1);
 for(const o of things()){if(px>=o.x-2&&px<=o.x+o.w+2&&py>=o.y-8&&py<=o.y+o.h+1){if(o.k=='crate'){const id=st.slots[o.i];return toast(id?`${GI[id].n} crate: ${st.stock[id]||0} records.`:'Empty crate. Stock it in the Stock tab.',1)}return toast({booth:'Neural listening pod.',arcade:'VR cabinet.',vend:'Fuel & soda dispenser. Sodas for humans, coolant for robots.',coffee:'Synth-caf bar. People with a cup wait longer in line.',bean:'Gravity chair.'}[o.k],1)}}});
/* ---------- cutscene ---------- */
let cut=null;
const CUT=[
 {art:'city',lines:[[null,'Amsterdam, 2069. The sea is higher now, but the canals still glow at night, and it still rains most days.']]},
 {art:'apt',lines:[[null,"A message arrives from Mom's lawyer bot. Attached: one hologram."],['Mom',"Hey, kiddo. It's me. If you're watching this, the shop is yours now."]]},
 {art:'past',lines:[[null,'Back when everyone swore vinyl was dead, Mom opened a record shop in a narrow canal house anyway.'],[null,'You grew up behind that counter, sorting crates and arguing with customers about B-sides.']]},
 {art:'dusty',lines:[[null,'The last few years were hard on her. The shop is dusty, dark, and down to two crates of records.']]},
 {art:'holo',lines:[['Mom','Everybody streams music straight into their heads now. But people still want something they can hold.'],['Mom','So dust off the crates, find out what people love, and keep the music playing. I love you, kiddo.']]},
 {art:'open',lines:[[null,'January 2070. You flip the sign, and the neon flickers on.'],[0,"Okay, Mom. Let's do this."]]}];
function startCut(){cut={i:0,l:0,ch:0,t:0};$('#cut').hidden=false;$('.screen').classList.add('cutting');cutUI()}
const cutLine=()=>CUT[cut.i].lines[cut.l];
function cutUI(){const [w,tx]=cutLine(),who=$('#cutWho');who.textContent=w===0?st.owner:(w||'');who.hidden=w==null;$('#cutTxt').textContent=tx.slice(0,cut.ch|0)}
function cutAdv(){if(!cut)return;const tx=cutLine()[1];if(cut.ch<tx.length){cut.ch=tx.length;return cutUI()}cut.ch=0;cut.l++;if(cut.l>=CUT[cut.i].lines.length){cut.l=0;cut.i++;cut.t=0;if(cut.i>=CUT.length)return endCut()}cutUI()}
function endCut(){cut=null;$('#cut').hidden=true;$('.screen').classList.remove('cutting');beginGame()}
function beginGame(){paused=false;speed=1;toast(`Doors open! ${st.owner} is running a ${STY[st.sty].n}.`);perkChoice();renderTab()}
$('#cut').addEventListener('click',e=>{if(e.target.closest('[data-a]'))return;cutAdv()});
const MOMH={kind:'human',style:'big',hair:'#dffbff',skin:'#bff4ff',shirt:'#7fe8ff',pants:'#4fc8e8'},MOMP={kind:'human',style:'big',hair:'#5a3a1e',skin:'#e0ac69',shirt:'#ff8a3d',pants:'#2a3446'},KID={kind:'human',style:'',hair:'#5a3a1e',skin:'#f1c27d',shirt:'#4ff3ff',pants:'#2a3446'};
function cityBG(t){const g=cx.createLinearGradient(0,0,0,144);g.addColorStop(0,'#0a0820');g.addColorStop(1,'#3a1050');cx.fillStyle=g;cx.fillRect(0,0,256,144);
 for(let i=0;i<15;i++){const bx=i*18-6,bh=50+((i*37)%70),by=144-bh;R(bx,by,16,bh,i%2?'#0e1226':'#141a34');for(let wy=by+4;wy<140;wy+=5)for(let wx=bx+2;wx<bx+14;wx+=3)if((wx*13+wy*7+i)%7<2)R(wx,wy,1,2,(wx+wy)%3?'#ffe27a':'#4ff3ff');if(i%4==1)R(bx+3,by+10,10,3,(t*2+i|0)%5?(i%8==1?'#ff4fd8':'#4ff3ff'):'#333')}
 for(let i=0;i<4;i++){const x=((t*(30+i*12)+i*90)%300)-20,y=26+i*13;R(x,y,8,2,['#ff4fd8','#4ff3ff','#ffb24f','#c6ff4f'][i]);R(x+(i%2?0:7),y,1,1,'#fff')}}
function rain(t,n){for(let i=0;i<n;i++){const x=(i*53+t*30)%256,y=(i*97+t*260)%150-6;R(x,y,1,4,'rgba(150,200,255,.45)')}}
function holo(x,y,sc,o){const fl=Math.sin(tP*23)>.93;cx.save();cx.globalAlpha=fl?.25:.65;cx.translate(x,y);cx.scale(sc,sc);person(0,0,o);cx.restore();for(let yy=y-18*sc;yy<y;yy+=3)R(x-6*sc,yy,12*sc,1,'rgba(5,6,12,.3)')}
function drawCut(){const a=CUT[cut.i].art,sh=a=='apt'||a=='past'||a=='dusty';if(sh){R(0,0,256,144,'#05060c');cx.save();cx.translate(0,-22)}drawCut0();if(sh)cx.restore()}
function drawCut0(){const t=cut.t,a=CUT[cut.i].art;
 if(a=='city'){canalView(0,0,256,144,.86,1);rain(t,50)}
 else if(a=='apt'){R(0,0,256,110,'#1a2238');for(let x=0;x<256;x+=16)R(x,0,1,110,'#222c46');R(0,110,256,34,'#141824');R(0,110,256,1,'#4ff3ff');
  canalView(160,18,80,64,.9,1);R(158,16,84,2,'#3a4458');R(158,82,84,2,'#3a4458');R(158,16,2,68,'#3a4458');R(240,16,2,68,'#3a4458');R(199,16,2,68,'#3a4458');
  R(60,100,64,3,'#3a4458');R(64,103,3,20,'#2a3446');R(117,103,3,20,'#2a3446');R(86,96,12,4,'#555d6a');R(88,95,8,1,'#4ff3ff');
  cx.fillStyle='rgba(79,243,255,.12)';cx.beginPath();cx.moveTo(88,95);cx.lineTo(76,60);cx.lineTo(108,60);cx.lineTo(96,95);cx.fill();
  if(cut.l>0)holo(92,92,1.6,MOMH);else if((t*3|0)%2)R(91,90,2,2,'#4ff3ff');person(150,128,OWN)}
 else if(a=='past'){R(0,0,256,88,'#5a3a22');for(let x=0;x<256;x+=12)R(x,0,4,88,'#6b4a2a');R(0,88,256,56,'#7a5a3a');for(let x=0;x<256;x+=8)for(let yy=88;yy<144;yy+=8)if(((x+yy)/8)%2)R(x,yy,8,8,'#6a4a2e');
  [[90,'#d94a38'],[118,'#3d6fd1'],[146,'#f2b134']].forEach(([x,c])=>{R(x,18,18,24,'#f7ecd9');R(x+1,19,16,22,c);R(x+5,23,8,8,'#111')});R(80,56,110,2,'#3a2414');for(let i=0;i<36;i++)R(82+i*3,46,2,10,['#d94a38','#f2b134','#3d6fd1','#8be04a'][i%4]);
  R(194,16,52,56,'#5a3a22');canalView(197,19,46,50,.35);R(219,19,2,50,'#5a3a22');R(197,42,46,2,'#5a3a22');
  person(44,102,MOMP);cx.save();cx.translate(60,104);cx.scale(.75,.75);person(0,0,KID);cx.restore();
  R(18,96,84,3,'#a0643a');R(18,99,84,14,'#6b3f22');R(76,92,14,4,'#333');R(78,91,10,1,'#111');R(82,91,2,1,(tP*6|0)%2?'#d94a38':'#f6c445');
  [[130,'#d94a38'],[160,'#f2b134'],[190,'#3d6fd1']].forEach(([x,c])=>{for(let j=0;j<6;j++)R(x+2+j*3,104+(j%2),2,7,j%2?c:'#111');R(x,110,20,10,'#8a5a30')});
  person(150,132,{kind:'human',style:'afro',hair:'#2a1a10',skin:'#8d5524',shirt:'#e8772e',pants:'#2f4f8f'});person(184,134,{kind:'human',style:'long',hair:'#c9a24a',skin:'#ffdbac',shirt:'#6b8e23',pants:'#3a5fa8'});person(118,136,{kind:'robot',style:'',shell:'#c8d0dc',glow:'#4ff3ff'});
  for(let i=0;i<3;i++)glyph('n',(82+i*12+Math.sin(t*2+i)*4)|0,(80-((t*10+i*8)%30))|0,'#f6c445');
  R(0,0,256,144,'rgba(255,170,80,.22)');R(0,0,256,6,'rgba(0,0,0,.35)');R(0,138,256,6,'rgba(0,0,0,.35)');R(0,0,6,144,'rgba(0,0,0,.35)');R(250,0,6,144,'rgba(0,0,0,.35)')}
 else if(a=='dusty'){R(0,0,256,70,'#141a26');R(0,70,256,18,'#0e121c');for(let x=0;x<256;x+=8)for(let yy=88;yy<144;yy+=8)R(x,yy,8,8,((x+yy)/8)%2?'#141824':'#10141e');
  R(222,26,32,62,'#2a3446');for(let yy=29;yy<67;yy+=3)R(225,yy,26,2,'#3a4458');R(225,67,26,19,'#1c2232');R(68,3,124,15,'#05060c');R(2,9,60,61,'#2a3446');canalView(5,12,54,55,.95,1);R(31,12,2,55,'#2a3446');R(5,37,54,2,'#2a3446');
  R(4,90,58,3,'#5a6478');R(4,93,58,14,'#141824');R(9,82,12,8,'#222a3a');
  [[96,'#ff4fd8'],[136,'#ffb24f']].forEach(([x,c])=>{for(let j=0;j<2;j++)R(x+3+j*4,104,2,7,j%2?c:'#111');R(x,110,20,10,'#2a3446');R(x,110,20,1,'#5a6478')});
  cx.strokeStyle='rgba(200,200,220,.35)';cx.lineWidth=1;cx.beginPath();cx.moveTo(0,22);cx.lineTo(0,0);cx.lineTo(22,0);cx.moveTo(0,0);cx.lineTo(16,16);cx.moveTo(0,10);cx.quadraticCurveTo(8,8,10,0);cx.moveTo(0,17);cx.quadraticCurveTo(13,13,17,0);cx.moveTo(256,0);cx.lineTo(240,14);cx.moveTo(256,10);cx.quadraticCurveTo(248,8,246,0);cx.stroke();
  const on=Math.sin(tP*13)>-.6;R(128,0,1,18,'#555');R(126,18,5,4,on?'#ffe9a8':'#554');if(on){cx.fillStyle='rgba(255,233,168,.08)';cx.beginPath();cx.moveTo(126,22);cx.lineTo(80,144);cx.lineTo(176,144);cx.lineTo(131,22);cx.fill()}
  for(let i=0;i<25;i++)R((i*41+t*5)%256,(i*29+t*3)%144,1,1,'rgba(220,220,230,.4)');
  person(150,128,OWN);R(0,0,256,144,'rgba(0,0,10,.3)')}
 else if(a=='holo'){R(0,0,256,144,'#05060c');for(let x=0;x<256;x+=16)R(x,0,1,144,'#0e1222');for(let yy=0;yy<144;yy+=16)R(0,yy,256,1,'#0e1222');
  R(108,130,40,6,'#3a4458');R(112,129,32,1,'#4ff3ff');cx.fillStyle='rgba(79,243,255,.1)';cx.beginPath();cx.moveTo(112,129);cx.lineTo(80,20);cx.lineTo(176,20);cx.lineTo(144,129);cx.fill();
  holo(128,124,5.5,MOMH);for(let i=0;i<14;i++)R(84+((i*37+t*20)%88),20+((i*53+t*15)%100),1,1,'rgba(160,250,255,.6)')}
 else{draw();R(0,0,256,144,`rgba(0,0,8,${Math.max(0,.9-t*.45).toFixed(3)})`)}}


/* ---------- shopper questions ---------- */
const HINT={rock:'neon night drives and retro synths',soul:'smooth grooves with a ton of bass',country:'twangy songs about life on Mars',jazz:'clever, complicated, slightly weird music',reggae:'slow, floaty low-gravity basslines',disco:'dance tracks written by AIs',punk:'loud, angry, anti-corporate noise',newwave:'catchy, glittery hologram bands',metal:'heavy, loud and clanky stuff',synth:'calm, spacey zero-gravity vibes',hiphop:'beats and rhymes you feel in your implants'};
let curQ=null;
function makeQ(c){const y=yF(),av=G.filter(g=>pop(g,y)>0),r=Math.random(),mix=g=>[g,...av.filter(x=>x.id!=g.id).sort(()=>Math.random()-.5).slice(0,2)].sort(()=>Math.random()-.5).map(o=>({l:o.n,ok:o.id==g.id}));
 if(r<.25&&c.f.id!='lp')return{text:`"Do you have anything on ${c.f.n}?"`,opts:[{l:'Yes, right over here',ok:hasF(c.f)},{l:"No, but try retro vinyl",ok:!hasF(c.f),vinyl:1},{l:"Sorry, I'm not sure",skip:1}]};
 if(r<.6){const a=pickAlb(c.g.id,y);if(a>=0)return{text:`"I loved ${ALB[a][1]} by ${ALB[a][0]}. What should I try next?"`,opts:[...mix(c.g),{l:"Sorry, I'm not sure",skip:1}]}}
 return{text:`"I'm looking for a gift. My friend loves ${HINT[c.g.id]}. What should I get?"`,opts:[...mix(c.g),{l:"Sorry, I'm not sure",skip:1}]}}
function openQ(c){curQ=c;const who=c.reg?REGS.find(x=>x.id==c.reg).n:{robot:'A robot shopper',cyborg:'A cyborg shopper',human:'A shopper',alien:'An alien shopper'}[c.kind]||'A shopper';
 ovOpen(`<h2>${esc(who)} asks</h2><p>${esc(c.q.text)}</p><div class="btns">${c.q.opts.map((o,i)=>`<button data-a="ans:${i}"${o.skip?' class="ghost"':''}>${esc(o.l)}</button>`).join('')}</div>`)}
function answerQ(i){const c=curQ;curQ=null;if(!c||c.st!='ask'||!cust.includes(c))return'';const o=c.q.opts[i];st.flags.ans=1;c.bub=null;c.ask=false;
 if(o.skip){leave(c,null);return'They shrug and wander out.'}
 if(o.ok){if(o.vinyl)c.f=F[0];c.helped=1;c.st='dig';c.t=.6;st.rep+=1;st.mon.helped=(st.mon.helped||0)+1;return pick(['"Perfect, thank you!"','"Oh, nice pick. I\'ll take it."','"You really know your stuff."'])}
 st.rep-=.3;leave(c,'x');return pick(['"Hmm, not really what I meant."','"That\'s not it at all."','"Never mind, thanks."'])}
function autoAnswer(c){c.bub=null;c.ask=false;if(st.staff.clerk&&Math.random()<.4+.15*st.staff.clerk){c.helped=1;c.st='dig';c.t=.6;floats.push({x:c.x,y:c.y-22,t:'+',c:'#4ff3ff',life:1})}else{st.rep-=.2;st.mon.unanswered=(st.mon.unanswered||0)+1;leave(c,null)}}
/* ---------- lighting (drawn at full resolution) ---------- */
function glow(x,y,r,c,a){const g=cx.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,c.replace('A',a));g.addColorStop(1,c.replace('A',0));cx.fillStyle=g;cx.fillRect(x-r,y-r,r*2,r*2)}
function lights(E,u,f){const night=Math.max(0,(f-.6)/.4),hx=E.n;
 cx.save();cx.globalCompositeOperation='lighter';
 glow(31,50,16,'rgba(255,79,216,A)',.14);if(u.lava)glow(208,80,22,`hsla(${(tP*25)%360},90%,60%,A)`,.14);if(u.fish)glow(209,54,20,'rgba(79,140,255,A)',.16);
 glow(32,96,46,'rgba(140,210,255,A)',.10*(1-night*.7));glow(238,92,30,'rgba(140,210,255,A)',.08*(1-night*.7));
 glow(130,11,48,u.neon?'rgba(255,79,216,A)':'rgba(79,243,255,A)',.10+night*.08);
 glow(130,59,60,'rgba(79,243,255,A)',.05+night*.05);
 glow(15,86,16,'rgba(79,243,255,A)',.12);
 if(u.neon)glow(238,49,20,'rgba(255,79,216,A)',.18);
 if(u.booth)glow(st.lay.booth.x+12,st.lay.booth.y+40,22,cust.some(c=>c.st=='booth')?'rgba(255,79,216,A)':'rgba(79,243,255,A)',.12);
 if(u.arcade)glow(st.lay.arcade.x+7,st.lay.arcade.y+9,16,'rgba(255,79,216,A)',.12);
 if(u.vend)glow(st.lay.vend.x+7,st.lay.vend.y+10,14,'rgba(79,243,255,A)',.1);
 if(u.coffee)glow(st.lay.coffee.x+13,st.lay.coffee.y+8,16,'rgba(255,178,79,A)',.1);
 if(u.video)glow(34,30,26,'rgba(79,243,255,A)',.12);
 glow(DFLOOR.x+DFLOOR.w/2,DFLOOR.y+5,28,['rgba(255,79,216,A)','rgba(79,243,255,A)','rgba(198,255,79,A)','rgba(255,178,79,A)','rgba(180,140,255,A)'][(tP*2|0)%5],.12);
 if(u.disco&&pop(GI.disco,yF())>.5)glow(128+Math.sin(tP*2)*60,120,40,'rgba(255,79,216,A)',.08);
 cx.restore();
 if(rainy())for(let i=0;i<14;i++){const wx=6+(i*17)%52,wy=13+((i*23+tP*(6+i%4)*3)%52);Rf(wx,wy,T,1+(i%3)*T,'rgba(220,240,255,.55)');Rf(wx,wy-2,T,2,'rgba(220,240,255,.15)')}
 const v=cx.createRadialGradient(128,80,60,128,80,170);v.addColorStop(0,'rgba(0,0,10,0)');v.addColorStop(1,`rgba(0,0,10,${(.35+night*.15).toFixed(2)})`);cx.fillStyle=v;cx.fillRect(0,0,256,144);
 cx.fillStyle='rgba(0,0,0,.10)';for(let yy=T*2;yy<144;yy+=1)cx.fillRect(0,yy,256,T)}

/* ---------- save files ---------- */
function exportSave(){save();try{const b=new Blob([JSON.stringify(st)],{type:'application/json'}),a=document.createElement('a'),nm=(st.name||'shop').replace(/[^a-z0-9]+/gi,'-').toLowerCase();a.href=URL.createObjectURL(b);a.download=`groove-tycoon-${nm}-${dateStr(st.m).replace(' ','-')}.json`;document.body.appendChild(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(a.href),2000);toast('Save file downloaded.',1)}catch(e){toast('Could not export the save.',1)}}
$('#impF').addEventListener('change',e=>{const file=e.target.files&&e.target.files[0];e.target.value='';if(!file)return;const rd=new FileReader();
 rd.onload=()=>{let s=null;try{s=JSON.parse(rd.result)}catch(err){}
  if(!s||s.v!=6||typeof s.m!='number'||!s.slots||!s.stock){toast('That is not a Groove Tycoon save file.',1);return}
  if(cut)endCut();st=s;party=null;walkOn=false;scene='in';cust=[];queue=[];floats=[];evQ=[];curEv=null;arranging=false;sel=null;if(modal)ovClose();paused=!!st.over;save();toast(`Loaded ${st.name}, ${dateStr(st.m)}.`,1);renderTab()};
 rd.readAsText(file)});
/* ---------- records: sleeves, bags, the record wall ---------- */
function disc(x,y,c,r=2.5){cx.fillStyle='#0c0c10';cx.beginPath();cx.arc(x,y,r,0,7);cx.fill();cx.strokeStyle='rgba(255,255,255,.22)';cx.lineWidth=T;cx.beginPath();cx.arc(x,y,r*.7,0,7);cx.stroke();cx.fillStyle=c;cx.beginPath();cx.arc(x,y,r*.4,0,7);cx.fill();cx.fillStyle='#000';cx.fillRect(x-T/2,y-T/2,T,T);Rf(x-r*.55,y-r*.6,T,T,'rgba(255,255,255,.55)')}
function tape(x,y,c){R(x,y,6,4,'#1c1c24');Rf(x+T,y+T,6-T*2,1+T,c);Rf(x+1+T,y+2,1,1,'#d8d8e0');Rf(x+3+T*2,y+2,1,1,'#d8d8e0');Rf(x+2+T,y+2+T,1+T,T,'#555');Rf(x,y,6,T,'rgba(255,255,255,.3)')}
const media=(tp,x,y,c)=>tp?tape(x-3,y-2,c):disc(x,y,c);
function shopBag(x,y){Rf(x+1,y-2,T,2,'#9aa6b8');Rf(x+5-T,y-2,T,2,'#9aa6b8');Rf(x+1,y-2,4,T,'#9aa6b8');R(x,y,6,7,'#e8f4ff');Rf(x+5,y,1,7,'rgba(0,0,0,.18)');R(x+1,y+2,4,3,'#ff4fd8');Rf(x+2,y+3,2,1,'#e8f4ff')}
function bagging(h,pr){const n=Math.min(4,Math.max(1,Math.ceil(h.qty/2))),c=h.g.c,tp=h.f&&h.f.id=='cas',p2=Math.min(1,pr/.8),done=Math.min(n,Math.floor(p2*n)),m=p2*n-done,BX=35+(pr>.85?(pr-.85)/.15*18:0),BY=83,S={x:30,y:88};
 const left=n-done-(done<n?1:0);
 for(let j=0;j<left;j++){if(tp){R(30,88-j*2,5,2,'#1c1c24');Rf(31,88-j*2,3,T,c)}else{R(30,89-j,5,1,'#0c0c10');Rf(32,89-j,1,T,c)}}
 for(let k=0;k<done;k++)media(tp,BX+2+k*.8,BY+(tp?0:.5),c);
 shopBag(BX,BY);
 let hx=32,hy=89;if(done<n){const sx=32,sy=tp?86-left*2:87-left,ex=BX+3,ey=BY-2;hx=sx+(ex-sx)*m;hy=sy+(ey-sy)*m-Math.sin(m*Math.PI)*1.5;media(tp,hx,hy,c);hy+=1}else if(pr<=.85){hx=BX;hy=BY+2}
 const d=Math.hypot(hx-S.x,hy-S.y),k2=Math.min(1,4/Math.max(d,.01)),ex2=S.x+(hx-S.x)*k2,ey2=S.y+(hy-S.y)*k2,steps=Math.ceil(d*k2*SC)+1;
 for(let i=0;i<=steps;i++){const t=i/steps;Rf(S.x+(ex2-S.x)*t,S.y+(ey2-S.y)*t,2*T,2*T,OWN.skin)}Rf(ex2-T,ey2-T,1,1,OWN.skin)}
function tapeWall(E){const sl=st.slots.filter(Boolean),pal=sl.length?sl.map(id=>GI[id].c):['#ff4fd8','#4ff3ff'],X=['#ff4fd8','#4ff3ff','#c6ff4f','#ffb24f','#e8f4ff','#b48cff'];
 R(68,71,124,16,'#0c1020');R(68,71,124,T,E.n);Rf(68,87-T,124,T,'rgba(79,243,255,.4)');
 for(let r=0;r<2;r++){R(69,77+r*8,122,1,'#3a4458');for(let i=0;i<19;i++){const x=71+i*6.3,c=(i+r*3)%4==0?pal[(i+r)%pal.length]:X[(i*5+r*2+st.m)%X.length];tape(Math.round(x*3)/3,72+r*8,c)}}}
let fixingL=0;function fixLounge(){const B=st.lay.bean;if(fixingL||B.length>=5)return;fixingL=1;B.length=0;for(let i=0;i<5;i++){const d={...LOUNGE[i]};B.push(blocked({...d,w:12,h:7},{k:'bean',i})?findFree(12,7):d)}fixingL=0}
function wallAlbs(){const y=Math.floor(yF()),sl=st.slots.filter(Boolean),all=ALB.map((x,i)=>i).filter(i=>ALB[i][2]<=y),a=all.filter(i=>sl.includes(ALB[i][3]));return a.length>=4?a:all}
const VCOL=['#111','#111','#c8102e','#111','#4ff3ff','#111','#ffd24f'];
function cover(x,y,s,i,v){const c=GI[ALB[i][3]].c,d=(v*5+i)%12,dk='#141824',P=(fx,fy,w,h,col)=>Rf(x+fx,y+fy,w,h,col),C=(fx,fy,r,col)=>{cx.fillStyle=col;cx.beginPath();cx.arc(x+fx,y+fy,r,0,7);cx.fill()};
 if(v%3==0){const vc=VCOL[(i+v)%VCOL.length];C(s,s/2,s*.46,vc);cx.strokeStyle='rgba(255,255,255,.18)';cx.lineWidth=T;cx.beginPath();cx.arc(x+s,y+s/2,s*.3,0,7);cx.stroke();C(s,s/2,s*.12,c)}
 cx.save();cx.beginPath();cx.rect(x,y,s,s);cx.clip();
 if(d==0){const g=cx.createLinearGradient(0,y,0,y+s);g.addColorStop(0,'#3a1a6a');g.addColorStop(.6,'#ff4f8a');g.addColorStop(1,'#ffb24f');cx.fillStyle=g;cx.fillRect(x,y,s,s);C(s/2,s*.62,s*.26,'#ffe24f');for(let k=0;k<3;k++)P(0,s*.7+k*1.1,s,T,'#3a1a6a')}
 else if(d==1){P(0,0,s,s,c);C(s/2,s*.42,s*.2,dk);P(s*.2,s*.62,s*.6,s*.4,dk)}
 else if(d==2){P(0,0,s,s,dk);C(s/2,s/2,s*.42,c);C(s/2,s/2,s*.3,dk);C(s/2,s/2,s*.12,c)}
 else if(d==3){P(0,0,s,s,'#e8e4dc');cx.fillStyle=c;cx.beginPath();cx.moveTo(x,y+s);cx.lineTo(x+s/2,y+s*.15);cx.lineTo(x+s,y+s);cx.fill();cx.fillStyle=dk;cx.beginPath();cx.moveTo(x+s*.3,y+s);cx.lineTo(x+s*.6,y+s*.45);cx.lineTo(x+s*.9,y+s);cx.fill()}
 else if(d==4){for(let a=0;a<3;a++)for(let b=0;b<3;b++)P(a*s/3,b*s/3,s/3,s/3,(a+b)%2?c:dk)}
 else if(d==5){P(0,0,s,s,c);for(let a=0;a<4;a++)for(let b=0;b<4;b++)C(1.2+a*2.4,1.2+b*2.4,.35+((a+b)%3)*.2,dk)}
 else if(d==6){P(0,0,s,s,dk);cx.fillStyle='#ffe24f';cx.beginPath();cx.moveTo(x+s*.6,y);cx.lineTo(x+s*.25,y+s*.55);cx.lineTo(x+s*.5,y+s*.55);cx.lineTo(x+s*.35,y+s);cx.lineTo(x+s*.8,y+s*.4);cx.lineTo(x+s*.55,y+s*.4);cx.fill()}
 else if(d==7){P(0,0,s,s,'#0a0e24');for(let k=0;k<5;k++)P((k*37)%s,(k*23)%s,T,T,'#fff');C(s/2,s/2,s*.25,c);cx.strokeStyle='#e8e4dc';cx.lineWidth=T*1.5;cx.beginPath();cx.ellipse(x+s/2,y+s/2,s*.45,s*.12,-.3,0,7);cx.stroke()}
 else if(d==8){P(0,0,s,s,c);cx.fillStyle='#fff';cx.beginPath();cx.ellipse(x+s/2,y+s/2,s*.4,s*.22,0,0,7);cx.fill();C(s/2,s/2,s*.18,'#2a6aff');C(s/2,s/2,s*.08,'#000')}
 else if(d==9){P(0,0,s,s,'#1a3a6a');cx.strokeStyle=c;cx.lineWidth=T*2;for(let k=0;k<3;k++){cx.beginPath();for(let q=0;q<=s;q+=.5){const yy=y+2.5+k*2.6+Math.sin(q*.9+k)*0.8;q?cx.lineTo(x+q,yy):cx.moveTo(x+q,yy)}cx.stroke()}}
 else if(d==10){P(0,0,s,s,dk);cx.font='3px "Press Start 2P",monospace';cx.textAlign='left';cx.textBaseline='top';cx.fillStyle=c;const w=ALB[i][0].replace(/^the /i,'').split(' ');cx.fillText(w[0].slice(0,4).toUpperCase(),x+1,y+1.2);cx.fillStyle='#fff';cx.fillText((w[1]||'').slice(0,4).toUpperCase(),x+1,y+5)}
 else{cx.fillStyle=c;cx.fillRect(x,y,s,s);cx.fillStyle=dk;cx.beginPath();cx.moveTo(x+s,y);cx.lineTo(x+s,y+s);cx.lineTo(x,y+s);cx.fill();C(s*.3,s*.3,s*.15,'#fff')}
 cx.restore();Rf(x,y,s,T,'rgba(255,255,255,.4)');Rf(x,y,T,s,'rgba(255,255,255,.2)');Rf(x+s,y+T,T*2,s,'rgba(0,0,0,.5)');Rf(x+T,y+s,s,T*2,'rgba(0,0,0,.4)')}
function recordWall(u){const A=wallAlbs(),L=A.length,o=st.m*5;
 R(70,47,122,1,'#3a2a1a');for(let i=0;i<11;i++){const x=71+i*11;cover(x,48,10,A[(i*7+o)%L],i);Rf(x+3,58.5,4,1,'#f4f1e8');Rf(x+3.6,58.8,2.8,T,'#c83a3a')}
 if(!u.posters){for(let r=0;r<2;r++)for(let c=0;c<6;c++){const x=75+c*13,y=22+r*12;Rf(x+4.5,y-1,1,1,'#7a8aa0');cover(x,y,10,A[(r*6+c+3+o)%L],r*6+c+2)}
  cx.font='2px "Press Start 2P",monospace';cx.textAlign='left';cx.textBaseline='top';cx.fillStyle='#ffd27a';cx.fillText('STAFF PICKS',152,24)}
 R(70,19,122,1,'#2a2a34');for(let k=0;k<5;k++){const lx=80+k*25;R(lx-1,19,3,2,'#3a3a48');R(lx,21,1,1,'#ffe9a8')}
 cx.save();cx.globalCompositeOperation='lighter';for(let k=0;k<5;k++){const lx=80+k*25,g=cx.createLinearGradient(0,21,0,60);g.addColorStop(0,'rgba(255,233,168,.16)');g.addColorStop(1,'rgba(255,233,168,0)');cx.fillStyle=g;cx.beginPath();cx.moveTo(lx-1,21);cx.lineTo(lx-9,60);cx.lineTo(lx+10,60);cx.lineTo(lx+2,21);cx.fill()}cx.restore()}
function drawTank(x,y){const W=30,H=25;R(x,y,W,H,'#2a3446');const g=cx.createLinearGradient(0,y+2,0,y+H-2);g.addColorStop(0,'#2a8ad8');g.addColorStop(1,'#0a2a5a');cx.fillStyle=g;cx.fillRect(x+1,y+2,W-2,H-4);
 R(x+1,y+H-5,W-2,3,'#c8a060');for(let k=0;k<14;k++)Rf(x+1.5+k*2,y+H-4.5+(k%2)*.7,T*2,T*2,['#8a6a3a','#e8d8a0','#a8805a'][k%3]);R(x+20,y+H-7,5,3,'#5a6478');
 for(const [px,hh,c] of [[x+4,10,'#2f8a3a'],[x+7,7,'#3aa84a'],[x+24,9,'#2f8a3a'],[x+27,6,'#3aa84a']])for(let k=0;k<hh;k++)Rf(px+Math.sin(tP*1.6+k*.5+px)*.8,y+H-5-k,1,1,c);
 for(let k=0;k<5;k++){const t=(tP*.5+k*.21)%1;Rf(x+5+Math.sin(tP*3+k)*.6,y+H-6-t*(H-9),T*2,T*2,'rgba(220,240,255,.7)')}
 const FISH2=[['#ff8a3d',1,'#fff',2.8,7,.13],['#4ff3ff',2,'#ff3a3a',2.2,11,.19],['#ffe24f',3,'',2.6,15,.11],['#ff6ab0',4,'',2,9,.23],['#5a8cff',5,'#ffe24f',3,13,.16],['#c6ff4f',6,'',1.8,17,.27]];
 for(const [c,o,band,len,yo,v] of FISH2){const span=W-8,ph=(tP*v*10+o*9)%(span*2),dir=ph<span?1:-1,fx=x+4+(ph<span?ph:span*2-ph),fy=y+yo-2+Math.sin(tP*1.3+o)*1.2,hh=len*.55;
  cx.fillStyle=c;cx.beginPath();cx.moveTo(fx-dir*len*.9,fy);cx.lineTo(fx-dir*(len*1.5),fy-hh*.9);cx.lineTo(fx-dir*(len*1.5),fy+hh*.9);cx.fill();cx.beginPath();cx.ellipse(fx,fy,len,hh,0,0,7);cx.fill();
  if(band){cx.fillStyle=band;cx.fillRect(fx-T,fy-hh*.8,T*2,hh*1.6)}Rf(fx+dir*len*.55-T/2,fy-hh*.35,T,T,'#000');Rf(fx-len*.5,fy-hh*.7,len,T,'rgba(255,255,255,.35)')}
 R(x,y,W,2,'#141824');R(x+2,y+2,W-4,T,'#ffe9a8');Rf(x+2,y+3,T,H-7,'rgba(255,255,255,.35)');Rf(x+1,y+2,W-2,T,'rgba(255,255,255,.3)');R(x,y+H-2,W,2,'#141824')}


/* ---------- shop pets ---------- */
let pets=[];
const BOWL={dog:{x:6,y:136},cat:{x:17,y:138}};
function petInit(){if(!st.pets)st.pets={dog:{h:80,n:'Biscuit'},cat:{h:80,n:'Pixel'}};if(!pets.length)pets=[{k:'dog',x:44,y:132,tx:44,ty:132,s:'sit',t:2,dir:1,walk:0},{k:'cat',x:30,y:118,tx:30,ty:118,s:'sleep',t:5,dir:-1,walk:0}]}
function petV(){if(!st.pets)return 0;let v=0;for(const k in st.pets){const h=st.pets[k].h;v+=h>=60?3:h<20?-3:0}return v}
function petSim(dt){petInit();for(const p of pets){const P0=st.pets[p.k];P0.h=Math.max(0,P0.h-dt*100/(MONTH*1.5));if(p.heart>0)p.heart-=dt;
  if(RD('feeder')&&P0.h<35&&p.s!='toBowl'&&p.s!='eat'){P0.h=100;p.warned=0;const b=BOWL[p.k];p.tx=b.x-(p.k=='dog'?4:2);p.ty=b.y+2;p.s='toBowl';feedT=2.5}
  if(P0.h<25&&!p.warned){p.warned=1;toast(`${P0.n} the ${p.k} is hungry! Feed them in the Pets tab, or tap them.`)}
  if(p.s=='walk'||p.s=='toBowl'){const dx=p.tx-p.x,dy=p.ty-p.y,d=Math.hypot(dx,dy),sp=(p.k=='cat'?13:16)*(P0.h<20?.6:1)*dt;if(Math.abs(dx)>.3)p.dir=dx>0?1:-1;
   if(d<=sp){p.x=p.tx;p.y=p.ty;if(p.s=='toBowl'){p.s='eat';p.t=3;p.dir=1}else{p.s=pick(['sit','sit','idle']);p.t=1+Math.random()*3}}else{p.x+=dx/d*sp;p.y+=dy/d*sp;p.walk+=dt}continue}
  if((p.t-=dt)>0)continue;
  if(p.s=='eat'){p.s='sit';p.t=2;p.heart=1.5;continue}
  const r=Math.random();
  if(party&&r<.55){p.s='dance';p.t=2+Math.random()*2;continue}
  if(p.k=='cat'&&r<.4){p.s='sleep';p.t=4+Math.random()*6;continue}
  if(p.k=='dog'&&r<.25){const cs=shoppers().filter(c=>!c.hide&&c.st!='out');if(cs.length){const c=pick(cs);p.tx=Math.max(66,Math.min(212,c.x+(Math.random()<.5?-9:9)));p.ty=Math.max(100,Math.min(142,c.y+3));p.s='walk';continue}}
  if(p.k=='dog'&&r<.35){p.s='sleep';p.t=3+Math.random()*4;continue}
  p.tx=6+Math.random()*(p.k=='cat'?120:205);p.ty=p.tx<64?112+Math.random()*30:100+Math.random()*42;p.s='walk'}}
function feed(k){petInit();const P0=st.pets[k],p=pets.find(q=>q.k==k),c=6*K();
 if(P0.h>90)return toast(`${P0.n} isn't hungry right now.`,1);if(st.cash<c)return toast('Not enough cash for pet food.',1);
 st.cash-=c;P0.h=100;p.warned=0;const b=BOWL[k];p.tx=b.x-(k=='dog'?5:3);p.ty=b.y+2;p.s='toBowl';toast(`You fill ${P0.n}'s bowl.`,1);beep(880,.06);renderTab()}
function patPet(k){petInit();const P0=st.pets[k],p=pets.find(q=>q.k==k);p.heart=1.5;floats.push({x:p.x,y:p.y-14,t:'h',c:'#ff4f6a',life:1.4});
 if(!st.done['pat'+k+st.m]){st.done['pat'+k+st.m]=1;st.rep=Math.min(100,st.rep+1);toast(`${P0.n} loves that. Customers think it's adorable. +1 rep.`,1)}else toast(`${P0.n} ${k=='dog'?'wags happily':'purrs'}.`,1);beep(1200,.05)}
function openPet(k){petInit();const P0=st.pets[k],h=Math.round(P0.h);
 ovOpen(`<h2>${esc(P0.n)} the ${k}</h2><p>${h>=60?(k=='dog'?'Tail going a mile a minute.':'Purring like a tiny engine.'):h<25?'Staring at the empty bowl. Pointedly.':'Doing fine, but would not say no to a snack.'} Fullness: ${h}%.</p><div class="btns"><button class="on" data-a="pfeed:${k}"${h>90?' disabled':''}>Feed (${money(6*K())})</button><button data-a="ppat:${k}">Pet ${k=='dog'?'him':'her'}</button><button class="ghost" data-a="close">Close</button></div>`)}
function bowls(){for(const k of ['dog','cat']){const b=BOWL[k],p=pets.find(q=>q.k==k),full=p&&(p.s=='toBowl'||(p.s=='eat'&&p.t>1));Rf(b.x,b.y+2,6,T*2,'rgba(0,0,0,.3)');R(b.x,b.y,6,2,k=='dog'?'#ff4fd8':'#4ff3ff');Rf(b.x,b.y,6,T,'rgba(255,255,255,.4)');if(full){Rf(b.x+T,b.y-T*2,6-T*2,T*2,'#8a5a30');Rf(b.x+1,b.y-T*2,1,T,'#b07a3a')}}}
const zlet=(x,y,c)=>{Rf(x,y,4*T,T,c);Rf(x+2*T,y+T,T,T,c);Rf(x+T,y+2*T,T,T,c);Rf(x,y+3*T,4*T,T,c)};
function drawPet(p){const P0=st.pets[p.k],f=p.dir,x=Math.round(p.x),hop=p.s=='dance'?Math.round(Math.abs(Math.sin(tP*8))*2):0,y=Math.round(p.y)-hop,
  Q=(dx,dy,w,h,c)=>R(f>0?x+dx:x-dx-w+1,y+dy,w,h,c),mv=p.s=='walk'||p.s=='toBowl',s=mv&&((p.walk*8|0)%2),a=mv&&s?1:2,b2=mv&&!s?1:2,wag=(tP*(p.s=='dance'||P0.h>60?10:4)|0)%2,hd=p.s=='eat'?3:0;
 Rf(x-5,p.y-T,10,1+T,'rgba(0,0,0,.3)');
 if(p.k=='dog'){const B='#b07a3a',D='#7a4a22',L='#ecd2a4';
  if(p.s=='sleep'){Q(-5,-3,10,3,B);Q(-3,-1,5,1,L);Q(4,-4,4,3,B);Q(8,-2,1,2,L);Q(4,-5,2,2,D);Q(6,-3,1,1,D);Q(8,-1,2,1,L);Q(-7,-2,2,1,B)}
  else if(p.s=='sit'||p.s=='idle'){Q(-3,-4,5,4,B);Q(0,-7,4,5,B);Q(1,-5,2,3,L);Q(2,-10,4,4,B);Q(6,-8,2,2,L);Q(7,-8,1,1,'#111');Q(4,-9,1,1,'#111');Q(2,-11,2,2,D);Q(2,-9,1,2,D);Q(1,-2,1,2,D);Q(3,-2,1,2,D);Q(-5,-2+wag,2,1,B);Q(2,-6,4,1,'#ff4fd8')}
  else{Q(-4,-2,1,a,D);Q(-2,-2,1,b2,D);Q(2,-2,1,b2,D);Q(4,-2,1,a,D);Q(-5,-5,10,3,B);Q(-3,-3,6,1,L);Q(4,-8+hd,4,4,B);Q(8,-6+hd,2,2,L);Q(9,-6+hd,1,1,'#111');Q(6,-7+hd,1,1,'#111');Q(4,-9+hd,2,2,D);Q(4,-7+hd,1,2,D);Q(4,-5,1,2,'#ff4fd8');Q(-7,-7+wag,2,1,B);Q(-6,-6,1,1,B)}
  Rf(x-4,y-5,8,T,'rgba(255,255,255,.2)')}
 else{const C='#e0883a',S2='#a8561e',W='#f4e6d0',E2='#5dff9a';
  if(p.s=='sleep'){Q(-4,-3,8,3,C);Q(-2,-3,1,1,S2);Q(0,-3,1,1,S2);Q(2,-4,3,3,C);Q(2,-5,1,1,C);Q(4,-5,1,1,C);Q(3,-3,1,1,S2);Q(-4,-1,7,1,S2)}
  else if(p.s=='sit'||p.s=='idle'){Q(-2,-5,4,5,C);Q(0,-4,2,3,W);Q(-1,-8,4,3,C);Q(-1,-9,1,1,C);Q(2,-9,1,1,C);Q(1,-7,1,1,E2);Q(-1,-4,1,1,S2);Q(-4,-1,3,1,S2);Q(-5,-2+wag,1,1,S2)}
  else{Q(-3,-2,1,a,C);Q(-1,-2,1,b2,C);Q(2,-2,1,b2,C);Q(3,-2,1,a,C);Q(-4,-4,8,2,C);Q(-2,-4,1,1,S2);Q(0,-4,1,1,S2);Q(3,-3,1,1,W);Q(3,-7+hd,4,3,C);Q(3,-8+hd,1,1,C);Q(6,-8+hd,1,1,C);Q(5,-6+hd,1,1,E2);Q(6,-5+hd,1,1,'#ff9aa8');Q(-5,-7,1,3,C);Q(-6,-8+wag,1,1,C)}}
 if(p.s=='sleep')for(let i=0;i<2;i++){const t=(tP*.8+i*.5)%1;zlet(x+(f>0?1:-3)+i*2,y-7-t*6,`rgba(232,244,255,${(1-t).toFixed(2)})`)}
 if(P0.h<25&&p.s!='toBowl'&&p.s!='eat'&&(tP*2|0)%2==0){R(x-3,y-19,8,6,'#e8f4ff');R(x,y-13,2,1,'#e8f4ff');R(x-2,y-16,6,2,'#ff4fd8');Rf(x-2,y-16,6,T,'#8a5a30')}
 if(p.heart>0)glyph('h',x-1,Math.round(y-15-(1.5-p.heart)*4),'#ff4f6a')}
function tPets(){petInit();const k=K();return['dog','cat'].map(id=>{const P0=st.pets[id],h=Math.round(P0.h),mood=h>=60?'<span class="up">happy, +3 vibe</span>':h<20?'<span class="dn">starving, -3 vibe</span>':h<40?'getting hungry':'content';
  return`<div class="row"><span class="sw" style="background:${id=='dog'?'#b07a3a':'#e0883a'}"></span><div class="nm"><b>${esc(P0.n)} the ${id}</b><small>Fullness ${h}% · ${mood}</small><span class="pb"><i style="width:${h}%"></i></span></div><div class="ac"><button data-a="feed:${id}"${h>90?' disabled':''}>Feed ${money(6*k)}</button><button class="ghost" data-a="ppat:${id}">Pet</button><button class="ghost" data-a="rename:${id}">Rename</button></div></div>`}).join('')+
 `<p class="note">Happy pets make the shop cozier and add vibe. They get hungry about every month and a half. You can also tap them on screen.</p><div class="btns"><button data-a="feed:both">Feed both</button></div>`}

/* ---------- parties ---------- */
let party=null;
const PARTY={store:{n:'Record store party',c:400,dur:28,rep:5},release:{n:'Album release party',c:700,dur:32,rep:8}};
function relAlbs(){const y=Math.floor(yF());return ALB.map((a,i)=>i).filter(i=>ALB[i][2]<=y&&ALB[i][2]>=y-1&&st.slots.includes(ALB[i][3])&&(st.stock[ALB[i][3]]||0)>0)}
function throwParty(kind,alb){const P0=PARTY[kind],c=P0.c*K();
 if(party)return toast('A party is already going!',1);if(st.done['p'+st.m])return toast('One party a month. Your neighbors need sleep.',1);if(st.cash<c)return toast('Not enough cash for that party.',1);
 if(kind=='release'&&!relAlbs().includes(alb))return toast('Stock that genre first.',1);
 st.cash-=c;st.done['p'+st.m]=1;party={kind,t:P0.dur,dur:P0.dur,alb,g:alb>=0?ALB[alb][3]:null,rev:0,sold:0,guests:0};
 if(party.g)st.fx.push({k:'g_'+party.g,v:1.6,until:st.m+1});
 paused=false;toast(kind=='release'?`Release party for ${albT(alb)} by ${albA(alb)}! The lights go down...`:'Party night! The lights go down and the doors fly open.');beep(523,.1);beep(659,.1,.1);beep(784,.1,.2);beep(1047,.2,.3)}
function partySim(dt){if(!party)return;party.t-=dt;if(party.t>0)return;const P0=PARTY[party.kind];st.rep=Math.min(100,st.rep+P0.rep);
 toast(`${party.kind=='release'?'The '+albT(party.alb)+' release party':'The party'} wraps up: ${party.guests} guests, ${party.sold} records, ${money(party.rev)}. +${P0.rep} rep.`);party=null;renderTab()}
function partyFX(E){if(!party)return;cx.save();cx.globalCompositeOperation='lighter';const cols=['rgba(255,79,216,A)','rgba(79,243,255,A)','rgba(198,255,79,A)','rgba(255,178,79,A)'];
 for(let i=0;i<4;i++)glow(128+Math.sin(tP*(.9+i*.37)+i*2)*100,116+Math.cos(tP*(1.1+i*.23)+i)*22,30,cols[i],.22);cx.restore();
 R(203,0,1,5,'#888');for(let yy=0;yy<6;yy++)for(let xx=0;xx<6;xx++)if(!((xx==0||xx==5)&&(yy==0||yy==5)))R(200+xx,5+yy,1,1,((xx+yy+(tP*6|0))%3)?'#c8d0dc':'#ffffff');
 for(let i=0;i<6;i++){const a=tP*1.3+i*1.05;cx.strokeStyle=cols[i%4].replace('A',.35);cx.lineWidth=T;cx.beginPath();cx.moveTo(203,8);cx.lineTo(203+Math.cos(a)*120,8+Math.abs(Math.sin(a))*140);cx.stroke()}
 for(let i=0;i<34;i++){const x=(i*37+tP*(10+i%5*4))%256,yy=(i*53+tP*(18+i%7*3))%144;Rf(x,yy,T*2,T*2,['#ff4fd8','#4ff3ff','#c6ff4f','#ffb24f'][i%4])}
 const txt2=party.kind=='release'?('RELEASE: '+albT(party.alb)).toUpperCase():'PARTY TONIGHT!';R(76,20,108,8,'#05060c');R(76,20,108,T,E.n);R(76,28-T,108,T,E.n);
 cx.font='4px "Press Start 2P",monospace';cx.textAlign='center';cx.textBaseline='middle';cx.fillStyle=(tP*3|0)%2?'#ff4fd8':'#4ff3ff';cx.fillText(txt2.length>24?txt2.slice(0,23)+'…':txt2,130,24.2)}
function tParty(){const k=K(),used=!!st.done['p'+st.m],R0=relAlbs();let h=`<p class="note">Throw one party a month. The shop goes dark, the lights come up and the crowds pour in: about three times the shoppers, more dancing and more sales.</p>`;
 if(party)h+=`<div class="row"><span class="sw" style="background:var(--or)"></span><div class="nm"><b>${party.kind=='release'?'Release party: '+esc(albT(party.alb)):'Party in full swing!'}</b><small>${Math.ceil(party.t)}s left · ${party.guests} guests · ${party.sold} records · ${money(party.rev)}</small><span class="pb"><i style="width:${(1-party.t/party.dur)*100}%"></i></span></div><div></div></div>`;
 else if(used)h+=`<p class="note"><span class="dn">You already threw a party this month. Next one in ${dateStr(st.m+1)}.</span></p>`;
 const dis=c=>party||used||st.cash<c?' disabled':'',c1=PARTY.store.c*k,c2=PARTY.release.c*k;
 h+=`<div class="cards"><div class="card"><h3>Record store party</h3><p>DJ, lasers, cheap synth-caf. Everyone in the city is invited. +${PARTY.store.rep} rep.</p><div class="ft"><span>${money(c1)}</span><button data-a="party:store"${dis(c1)}>Throw it</button></div></div>
 <div class="card"><h3>Album release party</h3><p>Launch a new album at midnight. Its fans turn up in force, it sells like crazy, and its genre stays hot all month. +${PARTY.release.rep} rep.</p>${R0.length?`<select id="relSel" aria-label="Album">${R0.map(i=>`<option value="${i}">${esc(albT(i))} · ${esc(albA(i))} (${ALB[i][2]})</option>`).join('')}</select>`:'<p class="note">No new albums (this year or last) in the genres you stock.</p>'}<div class="ft"><span>${money(c2)}</span><button data-a="party:release"${R0.length?dis(c2):' disabled'}>Throw it</button></div></div></div>`;
 return h}
/* ---------- walking: inside the shop and out on the canal ---------- */
let walkOn=false,scene='in',keys={},camX=0,strl=[],strT=0,bikes=[],bikeT=0;
const pl={x:26,y:96,path:[],pend:null,dir:1,walk:0,moving:false,sit:0,warn:0};
const REG={x:26,y:96},DOOR_IN={x:238,y:99},SW=1200,PX0=-300,DOORX=325;
const SPOTS=[{id:'door',x:DOORX,y:103,y0:64,y1:106,tip:'Tap the door to go back inside.'},{id:'cart',x:130,y:106,y0:84,y1:116,tip:'Tap the cart for a stroopwafel.'},{id:'bench',x:420,y:110,y0:102,y1:122,tip:'Tap the bench to sit for a moment.'},{id:'board',x:505,y:105,y0:80,y1:112,tip:'Tap the notice board to put up flyers (once a month).'}];
const atReg=()=>!walkOn||st.staff.clerk>0||(scene=='in'&&Math.hypot(pl.x-REG.x,pl.y-REG.y)<6);
function toggleWalk(){walkOn=!walkOn;keys={};Object.assign(pl,{x:REG.x,y:REG.y,path:[],pend:null,sit:0,warn:0,ride:null,drive:0,seat:null,dance:0});fishing=null;scene='in';
 if(walkOn){if(arranging)setArr(false);toast(st.staff.clerk?'Walk mode: your clerk bots cover the register.':'Walk mode: nobody gets served while you are away from the register!',1)}spdUI()}
function toggleDance(){if(!walkOn||modal)return;if(pl.ride||pl.drive||pl.seat!=null){toast('Hop off first, then dance.',1);return}
 pl.dance=pl.dance?0:1;pl.path=[];pl.pend=null;pl.sit=0;
 if(pl.dance)toast(scene=='in'&&onFloor(pl.x,pl.y)?'You hit the dance floor!':'Busting a move! Hit the light-up floor in the shop to dance with the crowd.',1);spdUI()}
function inOK(x,y){return(y>=99&&y<=142&&x>=6&&x<=244)||(y>=95&&y<99&&x>=8&&x<=66)}
const outOK=(x,y)=>x>=PX0+6&&x<=SW-6&&y>=102&&y<=133;
function walkTo(tx,ty,pend){if(pl.dance){pl.dance=0;spdUI()}pl.pend=pend||null;pl.sit=0;fishing=null;pl.seat=null;
 if(scene=='hboat'){pl.path=[{x:Math.max(10,Math.min(246,tx)),y:Math.max(104,Math.min(140,ty))}];return}
 if(scene=='out'&&pl.drive){pl.path=[{x:Math.max(PX0+61,Math.min(SW-19,tx)),y:137}];return}
 if(scene=='casino'){pl.path=[{x:Math.max(8,Math.min(248,tx)),y:Math.max(104,Math.min(142,ty))}];return}
 if(scene=='out'&&pl.ride){pl.path=[{x:Math.max(PX0+6,Math.min(SW-6,tx)),y:129}];return}
 if(scene=='out'){pl.path=[{x:Math.max(PX0+6,Math.min(SW-6,tx)),y:Math.max(102,Math.min(pend&&pend.k=='fish'?133:122,ty))}];return}
 const lane=y=>y<99,toLane=ty<99&&tx<64,from=lane(pl.y);let t=toLane?{x:Math.max(8,Math.min(60,tx)),y:96}:{x:Math.max(6,Math.min(244,tx)),y:Math.max(99,Math.min(142,ty))};
 if(pend=='exit')t={x:DOOR_IN.x,y:DOOR_IN.y};
 pl.path=from&&!toLane?[{x:64,y:96},{x:66,y:100},t]:!from&&toLane?[{x:66,y:100},{x:64,y:96},t]:[t]}
function arrive(){const p=pl.pend;pl.pend=null;if(!p)return;
 if(p=='exit')return goOut();
 if(p.k=='mount')return mount(p.v);
 if(p.k=='dance'){pl.dance=1;spdUI();return toast('You hit the dance floor!',1)}
 if(p.k=='sit'){if(cust.some(o=>o.bean===p.i))return toast('Someone grabbed that chair first.',1);pl.seat=p.i;tipUI();return toast(pick(['You sink into the gravity chair. Ahh.','The chair hums and lifts you an inch off the floor. Nice.']),1)}
 if(p.k=='rom')return openRom(p.id);if(p.k=='hb')return openHB();if(p.k=='fish')return startFish();
 if(p.k=='nap')return napHB();if(p.k=='rp'){setMusic(!music);spdUI();return toast(music?'You drop the needle. The cabin fills with music.':'You lift the needle. Just the sound of the canal now.',1)}if(p.k=='kit')return toast(high>0?'You eat cold noodles straight from the box. Life-changing.':'You make a cup of synth-caf in your tiny galley.',1);if(p.k=='hbexit')return leaveHB();
 if(p.k=='spot'&&pl.ride){dismount();const sp0=SPOTS.find(q=>q.id==p.id&&Math.abs(q.x-pl.x)<40)||SPOTS.find(q=>q.id==p.id);return walkTo(sp0.x,sp0.y,{k:'spot',id:p.id})}
 if(p.k=='cexit')return leaveCasino();if(p.k=='bj')return openBJ();if(p.k=='boss')return openBoss();if(p.k=='poker')return openPoker();if(p.k=='slots')return openSlots();
 if(p.k=='crate'){const id=st.slots[p.i];if(!id)return toast('Empty crate. Pick a genre for it in the Stock tab.',1);const c=crateCost();if(st.cash<c)return toast('Not enough cash to restock.',1);buyCrate(id,1);toast(`You restock the ${GI[id].n} crate (+50).`,1);renderTab()}
 if(p.k=='spot')doSpot(p.id)}
function goOut(){scene='out';Object.assign(pl,{x:DOORX,y:104,path:[],pend:null});keys={};toast('You step out onto the canal.',1);tipUI()}
function goIn(){if(pl.ride)dismount();scene='in';Object.assign(pl,{x:DOOR_IN.x,y:DOOR_IN.y+1,path:[],pend:null});keys={};tipUI()}
function doSpot(id){const k=K();
 if(id=='door')return goIn();
 if(id.startsWith('chess'))return openChess(+id.slice(5));if(id=='coffee')return openCoffee();if(id=='casino')return goCasino();if(id=='races')return openRaces();if(id=='vend')return openVend();
 if(id=='cart'){const c=3*k;if(st.cash<c)return toast('Not even enough for a stroopwafel...',1);st.cash-=c;floats.push({x:pl.x,y:pl.y-22,t:'h',c:'#ffb24f',life:1.4,out:1});return toast(high>0?'Best. Stroopwafel. Ever. You might cry a little.':'A warm stroopwafel. Caramel everywhere. Worth it.',1)}
 if(id=='bench'){pl.sit=4;return toast('You sit and watch the boats drift by.',1)}
 if(id=='board'){if(st.done['fly'+st.m])return toast('Your flyers are already up this month.',1);const c=40*k;if(st.cash<c)return toast('Not enough cash to print flyers.',1);st.cash-=c;st.done['fly'+st.m]=1;st.fx.push({k:'visits',v:1.1,until:st.m+1});st.rep=Math.min(100,st.rep+1);toast(`Flyers up (${money(c)}). More shoppers this month, +1 rep.`,1);renderTab()}}
function nearSpot(){return SPOTS.find(s=>Math.abs(s.x-pl.x)<12&&Math.abs(s.y-pl.y)<10)}
function walkTip(){if(queue.length&&!atReg())return'A customer is waiting at the register! Tap the counter to go back.';
 if(pl.dance)return'Dancing! Move or tap anywhere to stop. Press D to toggle.';
 if(scene=='in'&&pl.seat!=null)return'You are chilling in a gravity chair. Tap anywhere to get up, or hit Smoke.';
 if(scene=='hboat')return'Your houseboat. Tap the bunk to nap, the record player for music, the galley for a snack, or the door to go out.';
 if(fishing)return fishing.st=='bite'?'A BITE! Tap now!':'Fishing... tap the moment you see the "!".';
 if(scene=='out'&&pl.drive)return'Cruising! Tap along the canal to steer. Tap your boat (or press B) to moor and step off.';
 if(scene=='casino')return'The Lucky 7. Tap the poker table, the blackjack table or the slot machines to play. The Don sits in his booth. Exit is on the left.';
 if(scene=='out'&&pl.ride)return'Riding! Tap along the street to ride there. Tap yourself (or press B) to hop off.';
 if(scene=='out'){const vk=['bike','moto','skate'].find(k=>st.up[k]&&Math.abs(park[k]-pl.x)<14&&Math.abs(pl.y-121)<10);if(vk&&!nearSpot())return`Tap your ${vk=='bike'?'bike':vk=='skate'?'skateboard':'motorcycle'} to ride it (or press B).`}
 if(scene=='out'){const s=nearSpot();return s?s.tip:'Strolling along the canal. Tap anywhere to walk (or use the arrow keys).'}
 return'Tap the floor to walk. Tap a crate to restock it, the counter to serve, or the door to step outside.'}
function walkClick(px,py){
 if(st.up.lava){const bi=st.lay.bean.findIndex(b=>px>=b.x-2&&px<=b.x+14&&py>=b.y-8&&py<=b.y+8);if(bi>=0&&pl.seat!==bi){if(!freeChair(bi)){toast('Someone is already sitting there.',1);return true}const sp=spot.bean(bi);walkTo(sp.x,sp.y,{k:'sit',i:bi});return true}}
 if(px>222&&py>26&&py<100){walkTo(DOOR_IN.x,DOOR_IN.y,'exit');return true}
 if(px>=4&&px<=62&&py>=78&&py<=107){walkTo(REG.x,REG.y);return true}
 if(onFloor(px,py)){walkTo(Math.max(DFLOOR.x+4,Math.min(DFLOOR.x+DFLOOR.w-4,px)),Math.max(DFLOOR.y+4,Math.min(142,py)),{k:'dance'});return true}
 const cr=things().find(o=>o.k=='crate'&&px>=o.x-2&&px<=o.x+o.w+2&&py>=o.y-8&&py<=o.y+o.h+1);
 if(cr){const sp=spot.crate(cr.i);walkTo(sp.x,Math.min(142,sp.y+3),{k:'crate',i:cr.i});return true}
 walkTo(px,py);return true}
function streetClick(px,py){if(!walkOn)return;const wx=px+camX,s=SPOTS.find(s=>Math.abs(s.x-wx)<(s.id=='vend'?8:12)&&py>=s.y0&&py<=s.y1);
 if(fishing){if(fishing.st=='bite')return catchFish();if(py>=133)return toast('Patience... wait for a bite.',1);fishing=null}
 if(pl.drive){if(Math.abs(wx-(pl.x-21))<36&&py>=120)return stopDrive();return walkTo(wx+21,137)}
 if(!pl.ride){const n=romAt(wx,py);if(n){if(Math.abs(pl.x-n.x)<16&&Math.abs(pl.y-n.y)<12)return openRom(n.id);return walkTo(n.x+(pl.x<n.x?-10:10),n.y,{k:'rom',id:n.id})}
  const hx=st.hbx||300;if(st.up.hboat&&Math.abs(wx-hx)<34&&py>=125){if(Math.abs(pl.x-hx)<36&&pl.y>=118)return openHB();return walkTo(Math.max(hx-30,Math.min(hx+30,pl.x)),122,{k:'hb'})}
  if(py>=133){if(!st.up.rod)return toast('You need a fishing rod to fish here (Shop tab).',1);return walkTo(wx,133,{k:'fish'})}}
 if(pl.ride){if(Math.abs(wx-pl.x)<9&&py>pl.y-16&&py<pl.y+3)return dismount();if(s)return walkTo(s.x,129,{k:'spot',id:s.id});return walkTo(wx,129)}
 const veh=['bike','moto','skate'].find(k=>st.up[k]&&Math.abs(wx-park[k])<9&&py>=110&&py<=126);if(veh){if(Math.abs(pl.x-park[veh])<12&&Math.abs(pl.y-121)<10)return mount(veh);return walkTo(park[veh],121,{k:'mount',v:veh})}
 if(s){if(Math.abs(s.x-pl.x)<12&&Math.abs(s.y-pl.y)<10)return doSpot(s.id);return walkTo(s.x,s.y,{k:'spot',id:s.id})}walkTo(wx,py)}
function interact(){if(fishing&&fishing.st=='bite')return catchFish();if(pl.drive)return stopDrive();if(scene=='hboat'){if(pl.x>232)return leaveHB();if(pl.x<64)return napHB();return}
 if(scene=='casino'){if(pl.x<24)return leaveCasino();if(Math.hypot(pl.x-160,pl.y-130)<16)return openBJ();if(Math.hypot(pl.x-214,pl.y-112)<16)return openBoss();if(Math.hypot(pl.x-64,pl.y-134)<16)return openPoker();if(Math.hypot(pl.x-115,pl.y-106)<12)return openSlots();return}
 if(scene=='out'){if(pl.ride)return dismount();const s=nearSpot();if(s)return doSpot(s.id);return rideToggle()}
 if(Math.hypot(pl.x-DOOR_IN.x,pl.y-DOOR_IN.y)<12)return goOut();
 const cr=things().find(o=>o.k=='crate'&&Math.hypot(spot.crate(o.i).x-pl.x,spot.crate(o.i).y-pl.y)<12);if(cr){pl.pend={k:'crate',i:cr.i};arrive()}}
let tipT2=0;
function updPlayer(dt){if((tipT2+=dt)>.3){tipT2=0;tipUI()}if(pl.drive)st.hbx=pl.x-21;if(pl.stun>0){pl.stun-=dt;pl.moving=false;return}const sp=(pl.drive?45:pl.ride=='moto'?140:pl.ride=='bike'?75:pl.ride=='skate'?58:34)*(volt>0&&!pl.ride?1.6:1)*dt,ok=scene=='out'?(pl.drive?driveOK:pl.ride?rideOK:outOK):scene=='casino'?casOK:scene=='hboat'?hbOK:inOK,kx=(keys.ArrowRight?1:0)-(keys.ArrowLeft?1:0),ky=(keys.ArrowDown?1:0)-(keys.ArrowUp?1:0);
 if(pl.sit>0)pl.sit-=dt;
 if(queue.length&&!atReg()){if(!pl.warn){pl.warn=1;toast('A customer is waiting at the register!',1);tipUI()}}else if(pl.warn){pl.warn=0;tipUI()}
 if(kx||ky){fishing=null;pl.seat=null;if(pl.dance){pl.dance=0;spdUI()}pl.face=kx?(kx<0?2:3):(ky<0?1:0);pl.path=[];pl.pend=null;pl.sit=0;const nx=pl.x+kx*sp,ny=pl.y+ky*sp;if(ok(nx,ny)){pl.x=nx;pl.y=ny}else if(ok(nx,pl.y))pl.x=nx;else if(ok(pl.x,ny))pl.y=ny;pl.moving=true;pl.walk+=dt;
  if(scene=='in'&&ky<0&&pl.x>=228&&pl.y<=99.5)goOut();else if(scene=='out'&&!pl.ride&&ky<0&&Math.abs(pl.x-DOORX)<8&&pl.y<=102.5)goIn();else if(scene=='casino'&&kx<0&&pl.x<=9)leaveCasino();else if(scene=='hboat'&&kx>0&&pl.x>=245)leaveHB();return}
 if(pl.path.length){const t=pl.path[0],dx=t.x-pl.x,dy=t.y-pl.y,d=Math.hypot(dx,dy);if(d>.3)pl.face=Math.abs(dx)>Math.abs(dy)?(dx<0?2:3):(dy<0?1:0);if(d<=sp){pl.x=t.x;pl.y=t.y;pl.path.shift();if(!pl.path.length){pl.moving=false;arrive();tipUI()}}else{pl.x+=dx/d*sp;pl.y+=dy/d*sp}pl.moving=pl.path.length>0;pl.walk+=dt}else pl.moving=false}
document.addEventListener('keydown',e=>{if(!walkOn||modal||cut||/INPUT|SELECT/.test(e.target.tagName))return;if(e.key.startsWith('Arrow')){keys[e.key]=1;e.preventDefault()}else if(e.key=='e'||e.key=='E')interact();else if(e.key=='d'||e.key=='D')toggleDance();else if((e.key=='b'||e.key=='B')&&scene=='out'){if(pl.drive)stopDrive();else rideToggle()}});
document.addEventListener('keyup',e=>{delete keys[e.key]});
window.addEventListener('blur',()=>{keys={}});

/* ---------- the canal street ---------- */
function rndLook(){return{...(()=>{const kind=Math.random()<.05?'alien':pick(['robot','cyborg','human','human','human']);return{kind,spr:kind=='human'&&Math.random()<.8?pick([1,3,4]):undefined}})(),skin:pick(SK),shirt:pick(Math.random()<.5?SH70:SH80),pants:pick(PA),hair:pick(HC),shell:pick(SHELL),glow:pick(GLOW),implant:Math.random()<.5,style:pick(G).hair}}
function updStreet(dt){
 if((strT-=dt)<=0){strT=1.2+Math.random()*2.4;const d=Math.random()<.5?1:-1;strl.push({...rndLook(),x:d>0?PX0-8:SW+8,y:103+Math.random()*18,d,v:12+Math.random()*8,shop:Math.random()<.3,walk:0,moving:true})}
 for(const s of strl){if(s.shop&&Math.abs(s.x-DOORX)<2){s.y-=s.v*dt;if(s.y<101)s.gone=1}else{s.x+=s.d*s.v*dt;if(s.shop&&Math.sign(DOORX-s.x)!=s.d)s.x=DOORX}s.walk+=dt}
 strl=strl.filter(s=>!s.gone&&s.x>PX0-12&&s.x<SW+12);
 if((bikeT-=dt)<=0){bikeT=.8+Math.random()*2;const d=Math.random()<.5?1:-1;bikes.push({x:d>0?PX0-10:SW+10,d,v:45+Math.random()*25,c:pick(['#ff4fd8','#4ff3ff','#ffb24f','#e8e4dc','#c6ff4f']),look:rndLook(),kind:Math.random()<.4?'skate':'bike'})}
 for(const b of bikes)if(!b.crash)b.x+=b.d*b.v*dt;bikes=bikes.filter(b=>b.x>PX0-14&&b.x<SW+14&&!(b.crash&&b.ct>3.6));laneSim(dt);fishSim(dt);birdSim(dt)}
const BLOCKS=[[252,346],[960,1068],[1084,1200]],RACEDOOR=1142;
const HOUSES=(()=>{const a=[];let x=-4,i=0;while(x<SW){const b=BLOCKS.find(([s0,e])=>x>=s0&&x<e);if(b){x=b[1];continue}let w=30+(i*7)%14;const nb=BLOCKS.find(([s0])=>s0>x);if(nb&&x+w>nb[0])w=nb[0]-x;if(nb&&nb[0]-(x+w)>0&&nb[0]-(x+w)<20)w=nb[0]-x;a.push({x,w,top:10+(i*13)%18,c:HOUSE[(i*5)%HOUSE.length],g:i%3,i});x+=w;i++}return a})();
const CSHOP=HOUSES.find(h=>h.x<=720&&h.x+h.w>720);CSHOP.cs=1;HOUSES.forEach(h=>{if(h.x>=520&&h.x+h.w<=700&&!h.cs)h.rld=1});
const CHESS=[{x:-262,bot:null,a:{shell:'#c8a040',glow:'#ff4f6a'},b:{shell:'#7fa8c9',glow:'#4ff3ff'}},{x:-205,bot:{n:'Pawnbot 3000',d:1,stakes:[10,40]},b:{shell:'#e0c060',glow:'#c6ff4f'}},{x:-150,bot:{n:'Rook-9',d:2,stakes:[25,100]},b:{shell:'#c86a6a',glow:'#ffb24f'}},{x:-95,bot:{n:'Grandmaster Gearhart',d:3,stakes:[60,250]},b:{shell:'#9a8ac8',glow:'#ff4fd8'}}];
const VENDS=[[62,'vend1'],[214,'vend2'],[352,'vend3'],[470,'vend4'],[880,'vend2'],[1120,'vend1']];
const VSPOT=['Corner by the hotel','Outside the Mart','Next to your shop','By the bench','Coffeeshop corner','Outside the Lucky 7'],VINC=[45,55,65,50,80,95];
const vendPrice=i=>Math.round(VINC[i]*20*K()/10)*10,vendOwned=i=>!!(st.vends&&st.vends[i]),vendIncome=()=>VENDS.reduce((a,_,i)=>a+(vendOwned(i)?VINC[i]:0),0)*K();
const nearVend=()=>{let b=0;VENDS.forEach(([x],i)=>{if(Math.abs(x+7-pl.x)<Math.abs(VENDS[b][0]+7-pl.x))b=i});return b};
SPOTS.push({id:'coffee',x:CSHOP.x+(CSHOP.w>>1),y:103,y0:70,y1:106,tip:'Tap the coffeeshop to buy a joint.'},{id:'casino',x:1010,y:103,y0:60,y1:106,tip:'Tap the door to enter the Lucky 7.'},{id:'races',x:RACEDOOR,y:103,y0:40,y1:106,tip:'Tap the gate to bet on the robo-horse races.'});
CHESS.forEach((t,i)=>SPOTS.push({id:'chess'+i,x:t.x-9,y:114,y0:96,y1:124,tip:t.bot?`Tap the table to play chess against ${t.bot.n} for money.`:'Two robots, mid-game since 2061. Better not interrupt.'}));
VENDS.forEach(([x])=>SPOTS.push({id:'vend',x:x+7,y:103,y0:76,y1:106,tip:'Tap the vending machine to buy a snack, or buy the machine itself.'}));
function house(h,night,dusk){const{x,w,top,c,g,i}=h,light=c=='#e8dcc0',tr=light?'#7a6a5a':'#e8e4dc';
 R(x,top,w,100-top,c);Rf(x+w-1,top,1,100-top,'rgba(0,0,0,.25)');R(x,top,w,1,tr);
 if(g==0){R(x+3,top-4,w-6,4,c);R(x+7,top-8,w-14,4,c);R(x+11,top-11,w-22,3,c)}else if(g==1){R(x+5,top-7,w-10,7,c);R(x+8,top-12,w-16,5,c);R(x+4,top-7,2,2,tr);R(x+w-6,top-7,2,2,tr)}else for(let k=1;k<w/2;k++)R(x+k,top-k,w-2*k,1,c);
 R(x+(w>>1)-1,top-(g==2?w>>1:g==1?12:11)-2,2,3,'#1a1a1a');
 const cols=Math.max(1,Math.floor((w-4)/10));for(let wy=top+5;wy<78;wy+=14)for(let cI=0;cI<cols;cI++){const wx=x+3+cI*((w-6)/cols)+((w-6)/cols-6)/2|0,lit=night&&((wx*3+wy+i)%3);
  R(wx-1,wy-1,8,11,tr);R(wx,wy,6,9,lit?'#ffd27a':dusk?'#c88aa0':'#7fa8c0');R(wx+3,wy,1,9,tr);R(wx,wy+4,6,1,tr);if(!lit)Rf(wx,wy,2,T,'rgba(255,255,255,.4)')}
 if(i%4==1){R(x+3,82,w-6,3,['#c83a3a','#3a5a9a','#2f6a4a'][i%3]);for(let k=0;k<w-6;k+=4)R(x+3+k,85,2,1,['#c83a3a','#3a5a9a','#2f6a4a'][i%3]);R(x+4,86,w-16,13,night?'rgba(255,210,122,.55)':'rgba(140,190,220,.5)')}
 const VS=['sClub','sFood','sHotel','sInn','sEat','sBar'],AN=['a_red','a_cy','a_gr','a_bl','a_pk','a_or'],NC=['rgba(255,79,216,A)','rgba(255,178,79,A)','rgba(255,79,106,A)','rgba(93,255,154,A)','rgba(255,79,106,A)','rgba(93,255,154,A)'];
 if(h.cs)coffeeFront(x,w,night);else if(h.rld)rldFront(x,w,i,c,night);else if(i%3==0){spr(VS[(i/3|0)%6],x+3,42);SIGNS.push([x+7,56,NC[(i/3|0)%6]])}else if(i%3==2&&w>=32){spr(AN[i%6]+((tP*4+i|0)%3),x+w-17,38);SIGNS.push([x+w-9,54,'rgba(120,220,255,A)'])}
 if(!h.cs&&!h.rld&&i%4==1){const n=['sMarket','sShopping','sMart'][i%3];if(sprW(n)<=w)spr(n,x+((w-sprW(n))>>1),70)}
 R(x+w-11,85,7,15,'#2a1a14');R(x+w-12,84,9,1,tr);Rf(x+w-6,92,T*2,T*2,'#e0c060');R(x+w-12,99,9,1,'#6a6a72')}
function shopFront(night){const x=252,w=94,E=ERA[yF()<2075?0:yF()<2080?1:yF()<2085?2:3];
 R(x,12,w,88,'#141a2e');R(x+4,8,w-8,4,'#141a2e');R(x+10,4,w-20,4,'#141a2e');R(x,12,w,1,E.n);
 for(let r=0;r<2;r++)for(let c=0;c<5;c++){const wx=x+7+c*17,wy=17+r*13;R(wx,wy,9,9,'#2a3446');R(wx+1,wy+1,7,7,night||party?'#ffd27a':'#5a7fa0');R(wx+4,wy+1,1,7,'#2a3446')}
 R(x+6,44,w-12,12,'#05060c');R(x+6,44,w-12,T,E.n);R(x+6,56-T,w-12,T,E.n);
 cx.font='6px "Press Start 2P",monospace';cx.textAlign='center';cx.textBaseline='middle';cx.shadowColor=st.up.neon?'#ff4fd8':E.n;cx.shadowBlur=4*SC;cx.fillStyle=st.up.neon?'#ffd1f4':'#c8f8ff';cx.fillText(st.name.toUpperCase().slice(0,14),x+w/2,50.5);cx.shadowBlur=0;
 for(let k=0;k<w-8;k+=6){R(x+4+k,58,3,4,'#ff4fd8');R(x+7+k,58,3,4,'#e8f4ff')}
 R(x+6,62,52,36,'#0a0e1c');R(x+7,63,50,34,party?'rgba(255,79,216,.35)':'rgba(255,200,120,.28)');const A=wallAlbs();for(let i=0;i<4;i++)cover(x+10+i*12,74,9,A[(i*5+st.m)%A.length],i);R(x+6,86,52,2,'#2a3446');
 R(x+42,66,13,5,'#05060c');cx.font='3px "Press Start 2P",monospace';cx.fillStyle=(tP*2|0)%4?'#ff4f6a':'#5a1a2a';cx.fillText('OPEN',x+48.5,68.8);
 R(DOORX-8,64,16,36,'#2a3446');R(DOORX-6,66,12,33,'rgba(120,220,255,.25)');R(DOORX-6,66,12,T,'#9fefff');R(DOORX+3,81,1,4,'#c8d0dc');R(DOORX-9,99,18,1,'#7a8aa0')}
let SIGNS=[];
function drawStreet(){SIGNS=[];const f=party?.93:st.mt/MONTH,night=f>.72,dusk=f>.6;camX=Math.max(PX0,Math.min(SW-256,Math.round(pl.x-128)));
 R(0,0,256,40,sky(f));if(night)for(let i=0;i<14;i++)R((i*37)%256,(i*11)%22+2,1,1,'#fff');
 drawBirds(night);
 cx.save();cx.translate(-camX,0);
 parkBG(f,night);for(const h of HOUSES)house(h,night,dusk);shopFront(night);casinoFront(night);racesFront(night);
 R(PX0,100,SW-PX0,24,'#5c5c64');for(let x=PX0;x<SW;x+=12)R(x,100,1,24,'#4e4e56');R(PX0,111,SW-PX0,1,'#4e4e56');Rf(PX0,100,SW-PX0,T,'rgba(255,255,255,.2)');R(PX0,100,296,24,'#6a6a62');for(let x=PX0;x<-4;x+=8)for(let yy=100;yy<124;yy+=8)Rf(x+((yy/8)%2)*4,yy,4,T,'rgba(0,0,0,.12)');
 R(PX0,124,SW-PX0,2,'#8a8a92');R(PX0,126,SW-PX0,7,'#8a3a36');for(let x=PX0;x<SW;x+=10)R(x,129,5,T*2,'rgba(255,255,255,.35)');R(PX0,133,SW-PX0,2,'#4a4a52');
 R(PX0,135,SW-PX0,9,night?'#0e1630':dusk?'#3a2a50':'#2a4a5a');for(let i=0;i<50;i++)R(PX0+((i*31+tP*6)%(SW-PX0)),136+(i*5)%8,4,T,'rgba(255,255,255,.18)');
 for(const o of [0,470]){cx.save();cx.translate(o,0);R(370,139,72,5,'#2a3a2a');R(372,138,68,1,'#4a5a3a');R(380,131,48,7,'#c8a060');R(378,130,52,1,'#7a4a22');for(let k=0;k<5;k++)R(384+k*9,133,5,3,night?'#ffd27a':'#7fa8c0');[[392,'#ff4f6a'],[404,'#ffe24f'],[416,'#c6ff4f']].forEach(([px,c])=>{R(px,127,3,3,'#3a8a4a');R(px,126,2,1,c)});cx.restore()}
 const items=[];
 const tree=x=>items.push({b:124,f:()=>{R(x,98,2,26,'#3a2a20');R(x-8,76,18,14,'#2f5a3a');R(x-5,72,12,6,'#3a6a44');R(x-10,82,6,8,'#2a4a30');R(x+6,80,6,9,'#2a4a30');Rf(x-6,76,8,T,'rgba(255,255,255,.15)')}});
 const lamp=x=>items.push({b:124,f:()=>{R(x,78,1,46,'#2a2a32');R(x-2,76,5,2,'#2a2a32');R(x-1,78,3,1,night?'#ffe9a8':'#9a9aa2')}});
 [20,200,372,560,790,905,1076].forEach(tree);LAMPS.forEach(lamp);
 items.push({b:112,f:()=>spr('sEat247',84,81)});
 VENDS.forEach(([x,n],i)=>items.push({b:101,f:()=>{spr(n,x,81);if(vendOwned(i)){R(x+3,78,8,3,'#05060c');R(x+3,78,8,T,'#ff4fd8');Rf(x+4,79,6,1,(tP*2+i|0)%3?'#ff4fd8':'#ffd1f4');if((tP*.7+i*.37)%3<.4)glyph('$',x+5,72-((tP*.7+i*.37)%3)*8|0,'#ffe24f')}}}));[[101,'trash1'],[242,'trash1'],[458,'trash1']].forEach(([x,n])=>items.push({b:104,f:()=>spr(n,x,89)}));
 items.push({b:113,f:()=>{const x=118;R(x,100,24,12,'#c8d0dc');R(x,100,24,1,'#fff');R(x+2,103,20,5,'#ffb24f');R(x+3,104,4,3,'#c8803a');R(x+9,104,4,3,'#c8803a');R(x+15,104,4,3,'#c8803a');R(x+2,112,2,1,'#222');R(x+20,112,2,1,'#222');R(x+11,84,1,16,'#888');for(let k=0;k<11;k++)R(x+1+k*2,82+Math.abs(k-5)*.4|0,2,3,k%2?'#ff4fd8':'#e8f4ff');person(x+30,108,{kind:'human',style:'cap',hair:'#2a1a10',skin:'#c68642',shirt:'#ffb24f',pants:'#2a3446',apron:1})}});
 items.push({b:118,f:()=>{if(spr('benchO',399,99))return;const x=408;R(x,111,24,2,'#7a4a22');R(x,108,24,2,'#7a4a22');R(x+1,113,1,5,'#222');R(x+22,113,1,5,'#222')}});
 items.push({b:112,f:()=>{const x=496;R(x+2,96,1,16,'#2a2a32');R(x+16,96,1,16,'#2a2a32');R(x,82,19,14,'#3a4458');R(x+1,83,17,12,'#e8dcc0');[['#ff4fd8',2,84],['#4ff3ff',9,85],['#c6ff4f',3,90],['#ffb24f',11,90]].forEach(([c,ox,oy])=>R(x+ox,oy,5,4,c));if(st.done['fly'+st.m]){R(x+7,86,6,6,'#141824');R(x+8,87,4,2,'#ff4fd8')}}});
 for(let x=200;x<SW;x+=130)items.push({b:122,f:()=>{R(x,118,4,4,'#1a1a1a');R(x+8,118,4,4,'#1a1a1a');R(x+2,116,8,1,'#c83a3a');R(x+3,113,1,3,'#555')}});
 for(const k of ['bike','moto','skate'])if(st.up[k]&&pl.ride!=k)items.push({b:123,f:()=>vehicle(k,park[k],123,1,false)});
 items.push({b:104,f:()=>mob(984,104,1,1)});
 romNPCs().forEach(n=>items.push({b:n.y,f:()=>drawRom(n)}));
 items.push({b:100,f:()=>{R(606,78,1,22,'#2a2a32');R(596,74,22,5,'#2a4a9a');R(596,74,22,T,'#e8f4ff');cx.font='2.5px "Press Start 2P",monospace';cx.textAlign='center';cx.textBaseline='middle';cx.fillStyle='#e8f4ff';cx.fillText('DE WALLEN',607,76.7)}});
 CHESS.forEach((t,i)=>items.push({b:118,f:()=>chessTable(t,i)}));
 for(const s of strl)items.push({b:s.y,f:()=>person(s.x,s.y,{...s,face:s.shop&&Math.abs(s.x-DOORX)<2?1:s.d>0?3:2})});
 const meFront=!pl.drive&&!pl.ride&&pl.y>=125;
 if(!pl.drive&&!meFront)items.push({b:pl.y,f:()=>{if(pl.stun>0)for(let i=0;i<3;i++)glyph('+',Math.round(pl.x-1+Math.cos(tP*6+i*2.1)*4),Math.round(pl.y-21+Math.sin(tP*6+i*2.1)*1.5),'#ffe24f');if(pl.ride=='skate'){const f=pl.face==2?-1:1;skateboard(pl.x,pl.y+2);person(pl.x,pl.y,{...OWN,moving:pl.moving&&(tP*1.6)%1<.3,walk:tP,face:f<0?2:3});return}if(pl.ride){const f=pl.face==2?-1:1;vehicle(pl.ride,pl.x,pl.y,f,pl.moving);person(pl.x,pl.y-5,{...OWN,moving:false,walk:0,face:f<0?2:3});return}const sit=pl.sit>0;if(sit)person(pl.x,pl.y-2,{...OWN,moving:false,walk:0,face:0});else hero(pl.x,pl.y,pl.moving?pl.face:0)}});
 items.sort((a,b)=>a.b-b.b).forEach(i=>i.f());
 for(const b of bikes)drawLane(b);
 if(meFront)hero(pl.x,pl.y,pl.moving?pl.face:fishing?(fishing.bx<pl.x?2:3):0);
 for(const f of fires)drawFire(f);
 if(st.up.hboat)drawHB(st.hbx||300);
 if(fishing)drawFishing();
 if(fishAnim)drawFishAnim();
 cx.save();cx.globalCompositeOperation='lighter';glow(DOORX-40,80,40,party?'rgba(255,79,216,A)':'rgba(255,200,120,A)',.12+(night?.1:0));glow(299,50,44,st.up.neon?'rgba(255,79,216,A)':'rgba(79,243,255,A)',.12);
 if(night)LAMPS.forEach(x=>glow(x,80,30,'rgba(255,233,168,A)',.18));for(const [gx,gy,gc] of SIGNS)glow(gx,gy,16,gc,.1+(night?.12:.03));cx.restore();
 if(party)for(let i=0;i<4;i++)glyph('n',(DOORX-10+i*7+Math.sin(tP*2+i)*3)|0,(60-((tP*12+i*9)%26))|0,['#ff4fd8','#4ff3ff','#c6ff4f','#ffb24f'][i]);
 for(const fl of floats)if(fl.out)txt(fl.t,fl.x-fl.t.length*2,fl.y|0,fl.c);
 cx.restore();
 if(rainy())for(let i=0;i<40;i++)Rf((i*53+tP*20)%256,(i*97+tP*120)%150-6,T,3,'rgba(180,210,255,.45)');
 if(f>.6)R(0,0,256,144,`rgba(10,5,40,${(Math.min(1,(f-.6)/.3)*.3).toFixed(3)})`);
 const v=cx.createRadialGradient(128,80,60,128,80,170);v.addColorStop(0,'rgba(0,0,10,0)');v.addColorStop(1,'rgba(0,0,10,.35)');cx.fillStyle=v;cx.fillRect(0,0,256,144);
 cx.fillStyle='rgba(0,0,0,.10)';for(let yy=T*2;yy<144;yy+=1)cx.fillRect(0,yy,256,T)}
/* ---------- rides ---------- */
const park={bike:292,moto:268,skate:244},LAMPS=[-250,-150,-40,95,236,452,580,680,860];
const rideOK=(x,y)=>x>=PX0+6&&x<=SW-6&&y>=127&&y<=131;
function mount(k){if(!st.up[k])return;if(pl.ride)dismount();pl.dance=0;pl.ride=k;pl.x=park[k];pl.y=129;pl.path=[];pl.face=3;toast(k=='moto'?'VRRRM. The motorcycle roars to life.':k=='skate'?'You kick off on your skateboard.':'You hop on your bike. Ring ring!',1);beep(k=='moto'?110:1400,.15);tipUI()}
function dismount(){if(!pl.ride)return;park[pl.ride]=Math.max(10,Math.min(SW-10,pl.x));pl.ride=null;pl.y=121;pl.path=[];tipUI()}
function rideToggle(){if(pl.ride)return dismount();const k=['moto','bike','skate'].find(k=>st.up[k]&&Math.abs(park[k]-pl.x)<16&&Math.abs(pl.y-121)<12);if(k)mount(k);else if(st.up.bike||st.up.moto||st.up.skate)toast('Walk over to your ride first.',1)}
// A skateboard: coloured deck, grip tape and glowing wheels.
function skateboard(x,y,col){x=Math.round(x);y=Math.round(y);const c=col||'#ff4fd8';Rf(x-6,y+1,12,T,'rgba(0,0,0,.35)');R(x-5,y-1,10,1,c);R(x-6,y-2,1,1,c);R(x+5,y-2,1,1,c);Rf(x-4,y-1,8,T,'#222');R(x-4,y,2,1,'#4ff3ff');R(x+2,y,2,1,'#4ff3ff')}
function vehicle(k,x,y,f,mv){if(k=='skate')return skateboard(x,y-1);x=Math.round(x);y=Math.round(y);const P=(dx,dy,w,h,c)=>R(f>0?x+dx:x-dx-w+1,y+dy,w,h,c),L=(a,b,c2,d,col)=>{const n=Math.ceil(Math.hypot(c2-a,d-b)*SC)+1;for(let i=0;i<=n;i++){const t=i/n;Rf(x+(a+(c2-a)*t)*f-T,y+b+(d-b)*t-T,2*T,2*T,col)}},
  W=(dx,r)=>{const wx=x+dx*f;cx.strokeStyle='#111';cx.lineWidth=1.2;cx.beginPath();cx.arc(wx,y-r,r-.5,0,7);cx.stroke();cx.strokeStyle='#9aa6b8';cx.lineWidth=T;const a=mv?tP*12:0;cx.beginPath();cx.moveTo(wx+Math.cos(a)*(r-1),y-r+Math.sin(a)*(r-1));cx.lineTo(wx-Math.cos(a)*(r-1),y-r-Math.sin(a)*(r-1));cx.stroke()};
 Rf(x-8,y-T,16,1+T,'rgba(0,0,0,.35)');
 if(k=='bike'){W(-5,3);W(5,3);const c='#c83a3a';L(-5,-3,-1,-8,c);L(-1,-8,4,-8,c);L(4,-8,5,-3,c);L(-1,-8,0,-3,c);L(0,-3,-5,-3,c);P(-3,-9,3,1,'#111');L(4,-8,4,-10,'#555');L(4,-10,6,-10,'#555');P(5,-8,3,2,'#7a4a22')}
 else{if(mv)for(let i=0;i<3;i++){const t=(tP*3+i/3)%1;cx.fillStyle=`rgba(200,200,210,${(.4*(1-t)).toFixed(2)})`;cx.beginPath();cx.arc(x-f*(9+t*8),y-5-t*2,1+t*2,0,7);cx.fill()}
  W(-6,3.5);W(6,3.5);P(-5,-9,11,4,'#22222e');P(-1,-11,5,3,'#ff4fd8');Rf(x+(f>0?-1:-4),y-11,5,T,'rgba(255,255,255,.4)');P(-6,-10,5,1,'#111');L(6,-3.5,4,-11,'#9aa6b8');L(3,-12,5,-12,'#555');P(6,-9,1,2,'#ffe9a8');P(-8,-6,3,1,'#9aa6b8');Rf(x-6,y-2,12,T,'rgba(79,243,255,.9)')}}

/* ---------- smoking ---------- */
let high=0,highIn=0,smokeT=0,smokeK='',highMsgT=0,puffs=[],volt=0;
const RM=window.matchMedia&&matchMedia('(prefers-reduced-motion: reduce)').matches;
const HIGH_LINES=['The records are breathing.','You suddenly understand Quantum Jazz.','Is the cat judging you? The cat is judging you.','Biscuit is the best dog. Objectively.','Every song is the best song.','What if the canal is just a really long puddle?','You alphabetize a crate. Twice.'];
function smokeAct(k){const j=st.joints||0,c=st.cigs||0;
 if(!k){if(j&&c)return ovOpen(`<h2>Smoke something?</h2><p>You have ${j} joint${j==1?'':'s'} and ${c} cigarette${c==1?'':'s'}.</p><div class="btns"><button class="on" data-a="smoke:joint">Joint</button><button data-a="smoke:cig">Cigarette</button><button class="ghost" data-a="close">Never mind</button></div>`);k=j?'joint':'cig'}
 if(k=='joint'){if(!j)return;st.joints--;high=Math.min(90,high+45);highIn=high>45?highIn:0;highMsgT=5;toast(pick(['You spark up. The neon starts to hum.','Deep breath. The canal looks very, very blue.','Okay. Okay. That is strong.']),1)}
 else{if(!c)return;st.cigs--;toast(pick(['You light a cigarette and watch the street.','A quick smoke break. The register can wait. Probably.']),1)}
 smokeT=4;smokeK=k;spdUI()}
function openCoffee(){const c=8*K(),n=st.joints||0;ovOpen(`<h2>The Green Canal</h2><p>A cosy coffeeshop: lava lamps, slow Lunar Dub, and a menu longer than your record catalogue. You have ${n} joint${n==1?'':'s'}.</p><div class="btns"><button class="on" data-a="weed:smoke"${st.cash<c?' disabled':''}>Buy one and smoke it (${money(c)})</button><button data-a="weed:buy"${st.cash<c?' disabled':''}>Buy one for later (${money(c)})</button><button class="ghost" data-a="close">Leave</button></div>`)}
function weedAct(p){const c=8*K();if(st.cash<c)return toast('Not enough cash.',1);st.cash-=c;st.joints=(st.joints||0)+1;ovClose();if(p=='smoke')smokeAct('joint');else{toast('One joint, to go. Tap Smoke whenever you like.',1);spdUI()}}
const VEND_ITEMS=[{id:'cigs',n:'Pack of cigarettes',d:'10 cigarettes',c:9},{id:'soda',n:'Neon Fizz soda',d:'Glows in the dark. Tastes like blue.',c:2},{id:'volt',n:'VOLT energy drink',d:'Walk 60% faster for 40 seconds',c:4},{id:'snack',n:'Kelp crisps',d:'Crunchy. Salty. Probably vegan.',c:3}];
function openVend(){const k=K(),vi=nearVend(),own=vendOwned(vi),pr=vendPrice(vi);ovOpen(`<h2>${own?'Your':'Vending'} machine · ${VSPOT[vi]}</h2><p>${own?`It's yours! It earns about ${money(VINC[vi]*k)} a month, and snacks are free for the owner.`:'It hums, and a little screen scrolls: PAY WITH YOUR IMPLANT.'}</p>${own?'':`<p class="note">For sale: ${money(pr)}. Earns about ${money(VINC[vi]*k)} a month.</p>`}<div class="btns" style="flex-direction:column">${own?'':`<button class="on" data-a="vend:own${vi}"${st.cash<pr?' disabled':''}>Buy this machine (${money(pr)})</button>`}${VEND_ITEMS.map(v=>`<button data-a="vend:${v.id}"${!own&&st.cash<v.c*k?' disabled':''}>${v.n} (${own?'free':money(v.c*k)}): ${v.d}</button>`).join('')}<button class="ghost" data-a="close">Walk away</button></div>`)}
function vendAct(id){if(id.startsWith('own')){const i=+id.slice(3),pr=vendPrice(i);if(vendOwned(i)||st.cash<pr)return;st.cash-=pr;st.vends=st.vends||{};st.vends[i]=1;beep(523,.08);beep(659,.08,.08);beep(784,.12,.16);toast(`You bought the vending machine ${VSPOT[i].toLowerCase()}. It'll pay out every month.`,1);checkGoals();return openVend()}
 const v=VEND_ITEMS.find(x=>x.id==id),c=vendOwned(nearVend())?0:v.c*K();if(st.cash<c)return toast('Not enough cash.',1);st.cash-=c;ovClose();beep(520,.06);beep(390,.08,.08);
 if(id=='cigs'){st.cigs=(st.cigs||0)+10;toast('Clunk. A pack of 10 cigarettes. Tap Smoke to light one.',1)}
 else if(id=='soda')toast(high>0?'The soda is fizzing in COLOUR. Incredible.':'Neon Fizz. Your tongue is blue now.',1);
 else if(id=='volt'){volt=40;toast('VOLT! Your legs feel like they have turbo mode.',1)}
 else toast(high>0?'You eat the entire bag in four seconds. No regrets.':'Kelp crisps. Crunchy. Weirdly good.',1);spdUI()}
function ownerScreen(){if(walkOn&&scene=='in'&&pl.seat!=null&&st.lay.bean[pl.seat]){const b=st.lay.bean[pl.seat];return{x:b.x+6,y:b.y+8+hov(pl.seat)}}if(scene=='hboat')return{x:pl.x,y:pl.y+hbBob()};if(scene=='out')return{x:pl.x-camX,y:pl.y-(pl.ride?5:0)};if(scene=='casino')return{x:pl.x,y:pl.y};return walkOn?{x:pl.x,y:pl.y<99?pl.y-3:pl.y}:{x:26,y:93}}
function extraFX(dt){if(volt>0)volt-=dt;if(shakeT>0){shakeT-=dt;cv.style.transform=shakeT>0&&!RM?`translate(${((Math.random()-.5)*5).toFixed(1)}px,${((Math.random()-.5)*5).toFixed(1)}px)`:''}
 const o=ownerScreen();if(smokeT>0){smokeT-=dt;Rf(o.x+2,o.y-9,3,T*2,'#f4f1e8');if(smokeK=='joint')Rf(o.x+2,o.y-9,1,T*2,'#c8b890');Rf(o.x+5,o.y-9,T*2,T*2,(tP*6|0)%2?'#ff8a3d':'#ffd27a');if(Math.random()<dt*9)puffs.push({x:o.x+5,y:o.y-10,vx:(Math.random()-.3)*5,life:2.4,r:.8+Math.random()*.6,c:smokeK=='joint'?'200,230,200':'215,215,225'})}
 for(const q of puffs){q.life-=dt;q.y-=6*dt;q.x+=q.vx*dt;q.r+=dt*1.6;cx.fillStyle=`rgba(${q.c},${(q.life/2.4*.4).toFixed(3)})`;cx.beginPath();cx.arc(q.x,q.y,q.r,0,7);cx.fill()}puffs=puffs.filter(q=>q.life>0);
 if(high<=0)return;high-=dt;highIn+=dt;const I=Math.max(0,Math.min(1,high/8,highIn/4));
 if(!RM){cx.save();cx.setTransform(1,0,0,1,0,0);const H=cv.height,Wd=cv.width;for(let yy=0;yy<H;yy+=6){const off=Math.round(Math.sin(yy*.022+tP*2.2)*5*I);if(off)cx.drawImage(cv,0,yy,Wd,6,off,yy,Wd,6)}cx.restore()}
 cx.save();cx.globalCompositeOperation='overlay';cx.fillStyle=`hsla(${(tP*40)%360},90%,55%,${(.22*I).toFixed(3)})`;cx.fillRect(0,0,256,144);cx.globalCompositeOperation='lighter';for(let i=0;i<5;i++)glow(128+Math.sin(tP*.5+i*1.3)*110,72+Math.cos(tP*.4+i*2)*55,32,`hsla(${(tP*30+i*70)%360},100%,60%,A)`,.13*I);cx.restore();
 cv.style.filter=RM?'':`saturate(${(1+.7*I).toFixed(2)}) hue-rotate(${(Math.sin(tP*.6)*40*I).toFixed(1)}deg)`;
 if((highMsgT-=dt)<=0){highMsgT=11+Math.random()*6;toast(pick(HIGH_LINES),1)}
 if(high<=0){high=0;cv.style.filter='';toast('The world slowly stops wobbling.',1)}}

/* ---------- coffeeshop + casino fronts ---------- */
function coffeeFront(x,w,night){R(x+2,73,w-4,8,'#0a1a0a');R(x+2,73,w-4,T,'#5dff9a');R(x+2,81-T,w-4,T,'#5dff9a');
 cx.font='3px "Press Start 2P",monospace';cx.textAlign='center';cx.textBaseline='middle';cx.shadowColor='#5dff9a';cx.shadowBlur=3*SC;cx.fillStyle='#c6ff9a';cx.fillText('COFFEESHOP',x+w/2,77.3);cx.shadowBlur=0;
 for(let k=0;k<w-6;k+=4){R(x+3+k,82,2,3,'#2f8a3a');R(x+5+k,82,2,3,'#e0c040')}
 R(x+3,86,w-16,13,night?'rgba(150,255,120,.55)':'rgba(120,200,110,.45)');const lx=x+6;R(lx+2,89,1,6,'#3a8a2a');R(lx,90,2,1,'#5dbf3a');R(lx+3,90,2,1,'#5dbf3a');R(lx+1,88,3,1,'#5dbf3a');R(lx+5,92,2,4,'#ff6a3a');R(lx+5,90,2,2,'rgba(255,140,80,.7)');
 SIGNS.push([x+w/2,77,'rgba(93,255,154,A)'])}
function casinoFront(night){const x=960,w=108,D=1010;
 R(x,6,w,94,'#1a0c12');R(x+6,2,w-12,4,'#1a0c12');R(x,6,w,1,'#c8a040');R(x,99,w,1,'#c8a040');
 for(let r=0;r<2;r++)for(let c=0;c<6;c++){const wx=x+6+c*17,wy=12+r*14;R(wx,wy,10,10,'#2a1a10');R(wx+1,wy+1,8,8,(c+r)%3?'rgba(200,40,60,.6)':'#3a0a14');for(let k=0;k<8;k+=2)Rf(wx+1,wy+1+k,8,T,'rgba(0,0,0,.35)')}
 R(x+12,42,w-24,16,'#05060c');R(x+12,42,w-24,T,'#ff3a3a');R(x+12,58-T,w-24,T,'#ff3a3a');
 cx.textAlign='center';cx.textBaseline='middle';cx.font='8px "Press Start 2P",monospace';cx.shadowColor='#ff3a3a';cx.shadowBlur=5*SC;cx.fillStyle=(tP*1.5|0)%6?'#ffd27a':'#ff6a6a';cx.fillText('LUCKY 7',x+w/2,50.5);cx.shadowBlur=0;
 cx.font='4px serif';cx.fillStyle='#ff4a4a';cx.fillText('♠ ♥ ♦ ♣',x+w/2,39);
 for(let k=0;k<w-20;k+=6){R(x+10+k,62,3,4,'#7a0a14');R(x+13+k,62,3,4,'#c8a040')}
 R(D-9,66,18,34,'#2a1a10');R(D-8,68,16,32,'#5a0a14');R(D,68,T,32,'#2a0a0a');Rf(D-3,83,T*2,2,'#c8a040');Rf(D+2,83,T*2,2,'#c8a040');R(D-10,65,20,1,'#c8a040');
 for(const px of [D-17,D+15]){R(px,93,2,8,'#c8a040');R(px,92,2,1,'#ffd27a')}cx.strokeStyle='#b0102a';cx.lineWidth=1;cx.beginPath();cx.moveTo(D-15,95);cx.quadraticCurveTo(D-12,99,D-10,96);cx.moveTo(D+10,96);cx.quadraticCurveTo(D+12,99,D+15,95);cx.stroke();
 SIGNS.push([x+w/2,50,'rgba(255,58,58,A)'],[D,80,'rgba(255,80,80,A)'])}
function racesFront(night){const x=1084,w=116,D=RACEDOOR,P=['#ff4fd8','#4ff3ff','#c6ff4f','#ffb24f','#e8e4dc'];
 R(x+4,22,w-8,10,'#2a2a3a');R(x+2,20,w-4,3,'#3a3a4a');for(let k=0;k<w-12;k+=5)R(x+8+k,26+(k/5|0)%2,3,3,P[(k/5|0)%5]);
 for(const fx of [x+10,x+w-12]){R(fx,2,2,20,'#3a3a44');R(fx-4,0,10,4,night?'#ffe9a8':'#c8c8b0')}
 R(x,32,w,68,'#1e4a2e');R(x,32,w,1,'#e8e4dc');for(let k=0;k<w;k+=8)R(x+k,88,1,12,'#e8e4dc');R(x,88,w,1,'#e8e4dc');R(x,93,w,1,'#e8e4dc');
 R(x+8,38,w-16,18,'#05060c');Rf(x+8,38,w-16,T,'#c6ff4f');Rf(x+8,56-T,w-16,T,'#c6ff4f');
 cx.textAlign='center';cx.textBaseline='middle';cx.font='7px "Press Start 2P",monospace';cx.shadowColor='#c6ff4f';cx.shadowBlur=5*SC;cx.fillStyle=(tP*1.3|0)%7?'#e8ffd0':'#c6ff4f';cx.fillText('CANAL DOWNS',x+w/2,46);cx.shadowBlur=0;
 cx.font='3px "Press Start 2P",monospace';cx.fillStyle='#ffd27a';cx.fillText('ROBO-RACING',x+w/2,53);
 const fr=(tP*6|0)%2;for(const [hx,c,d] of [[x+16,'#ff4fd8',1],[x+w-28,'#4ff3ff',-1]]){const H=(dx,dy,ww,hh)=>R(d>0?hx+dx:hx-dx-ww+10,72+dy,ww,hh,c);H(0,-5,10,3);H(8,-8,3,3);H(10,-8,2,2);H(-2,-6,2,1);H(fr?0:1,-2,1,3);H(fr?8:9,-2,1,3)}
 R(D-12,62,24,38,'#141a14');R(D-11,64,22,36,'#2a3a2a');for(let k=0;k<22;k+=3)R(D-11+k,64,1,36,'#7a8a7a');R(D-13,60,26,3,'#c6ff4f');
 SIGNS.push([x+w/2,46,'rgba(198,255,79,A)'],[D,62,'rgba(198,255,79,A)'])}
/* ---------- Canal Downs robo-horse racing ---------- */
const HORSES=['Neon Mare','Chrome Stallion','Canal Comet','Lucky Volt','Sir Glitch','Turbo Tulip','Stroopwafel','Mars Express','Rusty Spur','Quantum Hoof','Dutch Courage','Bit Galloper','Midnight Diesel','Holo Hooves','Velvet Piston','Kroket Kid'],SILKS=['#ff4fd8','#4ff3ff','#c6ff4f','#ffb24f','#b48cff','#ff4a4a'];
let race=null;
function newField(){const nm=[...HORSES].sort(()=>Math.random()-.5),f=[];let tot=0;for(let i=0;i<6;i++){const fo=.2+Math.random()*.8;f.push({n:nm[i],c:SILKS[i],form:fo,x:12,v:0});tot+=Math.pow(2.6,fo*3)}
 for(const h of f)h.odds=Math.max(1,Math.round(.8/(Math.pow(2.6,h.form*3)/tot)-1));return{field:f,pick:-1,bet:0,st:'bet',msg:'Pick a horse, then place your bet.',order:[]}}
function openRaces(){race=race||newField();renderRace()}
function renderRace(){const R0=race,k=K();
 ovOpen(`<h2>Canal Downs robo-racing</h2><p class="note">Cash ${money(st.cash)} · six robo-horses, one winner. Better form, shorter odds. A winning bet pays its odds plus your stake back.</p><canvas id="raceCv" width="500" height="160" style="width:100%;image-rendering:pixelated;border-radius:4px"></canvas><p id="raceMsg"><b>${R0.msg}</b></p>`+
 (R0.st=='bet'?`<div class="row" style="flex-wrap:wrap">${R0.field.map((h,i)=>`<button data-a="race:pick:${i}" class="${R0.pick==i?'on':''}" style="color:${h.c}">${i+1} ${h.n} ${h.odds}/1</button>`).join('')}</div><div class="row">${[10,50,200].map(b=>{const a=Math.round(b*k);return`<button data-a="race:bet:${a}" ${R0.pick<0||st.cash<a?'disabled':''}>Bet ${money(a)}</button>`}).join('')}<button data-a="race:leave">Leave the track</button></div>`:
  R0.st=='done'?`<div class="row"><button data-a="race:next">Next race</button><button data-a="race:leave">Leave the track</button></div>`:''));
 drawRace()}
function drawRace(){const cv=$('#raceCv');if(!cv||!race)return;const g=cv.getContext('2d'),Q=(x,y,w,h,c)=>{g.fillStyle=c;g.fillRect(Math.floor(x)*2,Math.floor(y)*2,w*2,h*2)},t=tP;
 Q(0,0,250,80,'#14103c');for(let i=0;i<3;i++){Q(30+i*90,0,1,8,'#2a2a32');Q(27+i*90,0,7,2,'#ffe9a8')}Q(0,8,250,10,'#2a1a3a');
 for(let i=0;i<62;i++){const hop=race.st=='run'&&((t*6+i*1.7)|0)%4==0?1:0;Q(2+i*4,11-hop,2,2,['#f1c27d','#c68642','#8d5524','#e0ac69','#a8ff9a'][i%5]);Q(2+i*4,13-hop,2,3,SILKS[(i*7)%6])}
 Q(0,18,250,1,'#e8e4dc');race.field.forEach((h,i)=>{const ly=20+i*9;Q(0,ly,250,9,i%2?'#5e3c22':'#6a4428');Q(0,ly+8,250,1,'#4a2e18');Q(1,ly+2,3,5,h.c)});
 Q(0,74,250,1,'#e8e4dc');Q(0,75,250,5,'#2a5a2a');for(let y=19;y<74;y+=2){Q(234,y,1,1,(y/2|0)%2?'#fff':'#000');Q(235,y,1,1,(y/2|0)%2?'#000':'#fff')}
 race.field.forEach((h,i)=>{const mv=race.st=='run',fr=mv?((t*12+i*3)|0)%2:0,hx=Math.round(h.x),hy=27+i*9,b=mv&&fr==0?-1:0,D='#7a8494',B='#c8d0dc';
  Q(hx-1,hy+1,13,1,'rgba(0,0,0,.3)');if(fr==0){Q(hx,hy-2,1,3,D);Q(hx+2,hy-2,1,2,D);Q(hx+8,hy-2,1,2,D);Q(hx+10,hy-2,1,3,D)}else{Q(hx+1,hy-2,1,3,D);Q(hx-1,hy-2,1,2,D);Q(hx+9,hy-2,1,3,D);Q(hx+11,hy-2,1,2,D)}
  Q(hx-1,hy-5+b,12,3,B);Q(hx-3,hy-6+b,2,2,D);Q(hx+9,hy-8+b,3,3,B);Q(hx+11,hy-8+b,3,2,B);Q(hx+12,hy-8+b,1,1,'#ff3a3a');Q(hx+3,hy-4+b,4,1,h.c);Q(hx+3,hy-8+b,3,3,h.c);Q(hx+4,hy-10+b,2,2,'#f1c27d');Q(hx+4,hy-11+b,2,1,h.c)})}
function raceAct(p){if(!race)return;
 if(p=='leave'){race=null;return ovClose()}
 if(p=='next'){race=newField();return renderRace()}
 if(p.startsWith('pick:')){race.pick=+p.slice(5);const h=race.field[race.pick];race.msg=`You like ${h.n} at ${h.odds}/1.`;return renderRace()}
 if(p.startsWith('bet:')){const a=+p.slice(4);if(race.st!='bet'||race.pick<0||st.cash<a)return;st.cash-=a;race.bet=a;race.st='run';race.msg=`And they're off! You've got ${money(a)} on ${race.field[race.pick].n}.`;renderRace();
  let last=performance.now(),lead=-1,el=0;const R0=race;
  const step=now=>{if(race!==R0||race.st!='run')return;const dt=Math.min(.05,(now-last)/1000);last=now;el+=dt;
   race.field.forEach((h,i)=>{if(race.order.includes(i)){h.x+=30*dt;return}if(Math.random()<dt*1.6||!h.v)h.v=20+h.form*12+(Math.random()*12-6);h.x+=h.v*(1+(h.x>160?.35*h.form:0))*dt;if(h.x>=228)race.order.push(i)});
   const m=$('#raceMsg');let L=0;race.field.forEach((h,i)=>{if(h.x>race.field[L].x)L=i});
   if(race.order.length&&!race.win){race.win=1;const w=race.order[0];if(m)m.innerHTML=`<b>${race.field[w].n} wins it!</b>`;beep(784,.1);beep(1047,.12,.1);setTimeout(()=>raceEnd(R0,w),1600)}
   else if(L!=lead&&el>1&&!race.order.length){lead=L;if(m)m.innerHTML=`<b>${['%s takes the lead!','%s surges to the front!','Here comes %s!','%s is flying!'][Math.random()*4|0].replace('%s',race.field[L].n)}</b>`}
   drawRace();requestAnimationFrame(step)};requestAnimationFrame(step)}}
function raceEnd(R0,w){if(race!==R0)return;const h=race.field[w];
 if(w==race.pick){const pay=race.bet*(h.odds+1);st.cash+=pay;race.msg=`${h.n} WINS! You collect ${money(pay)} at ${h.odds}/1.`;if(h.odds>=8){st.rep=Math.min(100,st.rep+1);race.msg+=' The whole canal heard about that longshot. +1 rep.'}}
 else race.msg=`${h.n} wins. Your ${race.field[race.pick].n} fades in the stretch. Better luck next race.`;
 race.st='done';renderRace();renderTab()}
const MOBSKIN=['#e0ac69','#8d5524','#f1c27d','#c68642','#ffdbac','#5c3a1e'];
function mob(x,y,i,shades,white){person(x,y,{kind:'human',style:'none',hair:'#111',skin:MOBSKIN[i%6],shirt:white?'#e8e4dc':i%2?'#1c1c24':'#2a2a34',pants:white?'#d8d4cc':'#141418'});const hc=white?'#e8e4dc':'#141414';R(x-3,y-14,6,1,hc);R(x-2,y-16,4,2,hc);Rf(x-2,y-14-T,4,T,white?'#111':'#8a1a1a');if(shades)R(x-2,y-12,4,1,'#000')}

/* ---------- the Lucky 7 casino ---------- */
function goCasino(){if(pl.ride)dismount();scene='casino';Object.assign(pl,{x:20,y:118,path:[],pend:null});keys={};if(!st.flags.cas){st.flags.cas=1;toast('The bouncer looks you up and down. "Boss says you\'re alright. Go on in."')}else toast('You slip past the velvet rope into the Lucky 7.',1);tipUI()}
function leaveCasino(){scene='out';Object.assign(pl,{x:1010,y:104,path:[],pend:null});keys={};tipUI()}
const casOK=(x,y)=>x>=8&&x<=248&&y>=104&&y<=142;
function casinoClick(px,py){if(!walkOn)return;
 if(px<26&&py>44&&py<112)return walkTo(10,116,{k:'cexit'});
 if(px>=124&&px<=196&&py>=96&&py<=126){if(Math.hypot(pl.x-160,pl.y-130)<16)return openBJ();return walkTo(160,130,{k:'bj'})}
 if(px>=26&&px<=104&&py>=96&&py<=128)return walkTo(64,134,{k:'poker'});
 if(px>=196&&py>=62&&py<=108)return walkTo(214,112,{k:'boss'});
 if(px>=106&&px<=124&&py>=74&&py<=102)return walkTo(115,106,{k:'slots'});
 walkTo(px,py)}
function drawCasino(){
 R(0,0,256,80,'#2a0a12');for(let x=0;x<256;x+=12)for(let yy=4;yy<78;yy+=12){R(x+5,yy,2,1,'#4a1420');R(x+4,yy+1,4,1,'#4a1420');R(x+5,yy+2,2,1,'#4a1420')}
 R(0,80,256,20,'#3a1e10');for(let x=0;x<256;x+=16)R(x+1,82,14,16,'#4a2814');R(0,80,256,1,'#c8a040');R(0,99,256,1,'#1a0c06');
 for(let x=0;x<256;x+=8)for(let yy=100;yy<144;yy+=8){R(x,yy,8,8,((x+yy)/8)%2?'#0e3a24':'#0a2e1c');Rf(x+4,yy+4,T,T,'rgba(200,160,64,.5)')}
 cx.textAlign='center';cx.textBaseline='middle';cx.font='7px "Press Start 2P",monospace';
 cx.shadowBlur=5*SC;cx.shadowColor='#5dff9a';cx.fillStyle='#c6ffd8';cx.fillText('POKER',64,40);cx.shadowColor='#ff3a3a';cx.fillStyle=(tP*2|0)%7?'#ffd27a':'#ff7a7a';cx.fillText('BLACKJACK',160,40);cx.shadowBlur=0;
 for(const [fx2,c] of [[112,'#3a5a9a'],[208,'#7a3a2a']]){R(fx2-9,12,18,14,'#c8a040');R(fx2-8,13,16,12,c);R(fx2-6,17,12,6,'rgba(255,255,255,.15)')}
 for(const ch of [64,160]){R(ch,0,1,6,'#c8a040');R(ch-6,6,13,2,'#c8a040');for(let k=0;k<5;k++)R(ch-6+k*3,8,1,2+(k%2),'#ffe9a8')}
 R(2,50,22,50,'#1a0c06');R(4,52,18,48,'#3a1e10');R(12,52,T,48,'#1a0c06');Rf(8,76,T*2,2,'#c8a040');Rf(15,76,T*2,2,'#c8a040');R(6,44,14,5,'#05060c');cx.font='3px "Press Start 2P",monospace';cx.fillStyle='#ff4a4a';cx.fillText('EXIT',13,46.7);
 R(194,60,60,40,'#5a0a14');for(let k=0;k<5;k++)for(let r=0;r<3;r++)Rf(198+k*12,64+r*11,1,1,'#2a0004');R(194,60,60,1,'#c8a040');
 for(const sx of [108,118]){R(sx,78,9,22,'#c8a040');R(sx+1,79,7,20,'#7a1a1a');R(sx+2,82,5,5,'#111');for(let k=0;k<3;k++)Rf(sx+2+k*1.67,83.5,1.33,2,['#ff4a4a','#ffd27a','#5dff9a','#4ff3ff'][((tP*(6+k)+sx)|0)%4]);R(sx+9,82,1,6,'#888');R(sx+9,81,1,1,'#ff3a3a')}
 const items=[];
 const pokerT=()=>{cx.fillStyle='#3a1e10';cx.beginPath();cx.ellipse(64,116,36,11,0,0,7);cx.fill();cx.fillStyle='#0e6a3a';cx.beginPath();cx.ellipse(64,115,33,9,0,0,7);cx.fill();
  for(const [qx,qy,c] of [[50,113,'#ff4a4a'],[76,113,'#4ff3ff'],[64,118,'#ffd27a'],[42,117,'#e8e4dc'],[86,117,'#ff4a4a']])for(let k=0;k<3;k++)Rf(qx,qy-k*T*2,2,T*2,c);for(let k=0;k<5;k++)R(56+k*3,113,2,3,'#f4f1e8')};
 const bjT=()=>{cx.fillStyle='#3a1e10';cx.beginPath();cx.ellipse(160,110,36,14,0,0,Math.PI);cx.fill();R(124,108,72,3,'#3a1e10');cx.fillStyle='#0e6a3a';cx.beginPath();cx.ellipse(160,110,33,11,0,0,Math.PI);cx.fill();R(150,110,20,2,'#2a1a10');
  cx.font='2px "Press Start 2P",monospace';cx.fillStyle='#e0c060';cx.fillText('PAYS 3 TO 2',160,117);if(bj&&bj.p.length){bj.d.forEach((c,i)=>R(152+i*4,112,3,4,'#f4f1e8'));bj.p.forEach((c,i)=>R(152+i*4,118,3,4,'#f4f1e8'))}};
 items.push({b:118,f:pokerT},{b:121,f:bjT});
 [[38,113,0],[90,113,2],[52,108,3],[76,108,4]].forEach(([x,y,i])=>items.push({b:y,f:()=>mob(x,y,i,i==3)}));
 items.push({b:106,f:()=>{person(160,106,{kind:'robot',style:'',shell:'#c8a040',glow:'#ff3a3a',apron:0,arm:bj&&bj.st=='play'})}});
 items.push({b:101,f:()=>{mob(224,98,2,0,1);R(206,96,36,5,'#2a1a10');R(206,96,36,1,'#c8a040');Rf(229,92,2,T*2,'#5a3a1e');Rf(231,92,T*2,T*2,(tP*4|0)%2?'#ff6a2a':'#ffd27a')}});
 items.push({b:116,f:()=>mob(198,116,5,1)},{b:116,f:()=>mob(250,116,1,1)});
 if(walkOn)items.push({b:pl.y,f:()=>hero(pl.x,pl.y,pl.moving?pl.face:0)});
 items.sort((a,b)=>a.b-b.b).forEach(i=>i.f());
 for(let i=0;i<3;i++){const t=(tP*.25+i/3)%1;cx.fillStyle=`rgba(200,200,200,${(.25*(1-t)).toFixed(2)})`;cx.beginPath();cx.arc(232+Math.sin(t*6+i)*3,90-t*30,1+t*4,0,7);cx.fill()}
 cx.save();cx.globalCompositeOperation='lighter';glow(64,8,40,'rgba(255,220,150,A)',.14);glow(160,8,40,'rgba(255,220,150,A)',.14);glow(64,112,40,'rgba(93,255,154,A)',.08);glow(160,112,40,'rgba(255,200,120,A)',.08);glow(64,40,30,'rgba(93,255,154,A)',.1);glow(160,40,40,'rgba(255,58,58,A)',.12);glow(13,46,10,'rgba(255,58,58,A)',.15);cx.restore();
 cx.fillStyle='rgba(90,40,60,.10)';cx.fillRect(0,0,256,144);
 const v=cx.createRadialGradient(128,80,50,128,80,160);v.addColorStop(0,'rgba(0,0,10,0)');v.addColorStop(1,'rgba(0,0,10,.5)');cx.fillStyle=v;cx.fillRect(0,0,256,144);
 for(const fl of floats)if(fl.out)txt(fl.t,fl.x-fl.t.length*2,fl.y|0,fl.c);
 cx.fillStyle='rgba(0,0,0,.10)';for(let yy=T*2;yy<144;yy+=1)cx.fillRect(0,yy,256,T)}
function loanAmts(){return[1000,5000,20000].map(v=>Math.round(v*K()/100)*100)}
const LOANCAP=()=>Math.round(60000*K());
function openBoss(){const owed=st.loan||0;ovOpen(`<h2>Don Vinnie "The Needle"</h2><p>${pick(['"You run that little record shop on the canal? Nice place. Be a shame if somebody... scratched the records."','"Sit. Relax. Nobody leaves the Lucky 7 unhappy. Broke, sometimes. But happy."','"My mother loved Chrome Funk. You got any Lady Hydraulic? On vinyl? We should talk."'])}</p>
 <p class="note">${owed?`You owe the Don ${money(owed)}. No interest. For now.`:'"Need cash? I lend to friends. Zero interest. For now."'}</p>
 <div class="btns">${loanAmts().map(v=>`<button data-a="bossq:borrow${v}"${owed+v>LOANCAP()?' disabled':''}>Borrow ${money(v)}</button>`).join('')}${owed?`<button class="on" data-a="bossq:repay"${st.cash<=0?' disabled':''}>Repay ${money(Math.min(owed,Math.max(0,st.cash)))}</button>`:''}<button data-a="bossq:job">Ask for work</button><button class="ghost" data-a="close">Back away slowly</button></div>`)}
function bossAct(p){if(p.startsWith('borrow')){const v=+p.slice(6);if((st.loan||0)+v>LOANCAP())return;st.cash+=v;st.loan=(st.loan||0)+v;beep(523,.08);beep(784,.1,.08);toast(`Don Vinnie slides you ${money(v)}. "Pay me back when you can. I'm a patient man."`,1);return openBoss()}
 if(p=='repay'){const v=Math.min(st.loan||0,Math.max(0,st.cash));if(!v)return;st.cash-=v;st.loan-=v;toast(st.loan?`You repay ${money(v)}. The Don nods.`:`Paid in full. "Pleasure doing business," says the Don.`,1);return openBoss()}
 ovClose();toast('"Come back when you\'ve got a branch on Mars, kid."',1)}
function donRescue(){const need=Math.ceil((-st.cash+1500*K())/100)*100;return{t:'A visit from Don Vinnie',x:`The bank is about to change your locks. A long black hover-car pulls up outside, and Don Vinnie steps out. "I like your shop, kid. Let me help. ${money(need)}, zero interest. For now."`,
 o:[{l:`Take the Don's money (${money(need)})`,f:()=>{st.cash+=need;st.loan=(st.loan||0)+need;st.debt=0;return`You're back in the black. You owe Don Vinnie ${money(st.loan)}. Repay him at the Lucky 7.`}},{l:'Refuse, and let the bank take the shop',f:()=>{setTimeout(()=>over(false),60);return'"Your funeral," says the Don.'}}]}}
let bj=null;const SUITS=['♠','♥','♦','♣'],CR=['A','2','3','4','5','6','7','8','9','10','J','Q','K'];
const dealC=()=>({r:pick(CR),s:pick(SUITS)});
function hv(h){let v=0,a=0;for(const c of h){if(c.r=='A'){a++;v+=11}else v+=['J','Q','K'].includes(c.r)?10:+c.r}while(v>21&&a){v-=10;a--}return v}
const bets=()=>[10,50,200,1000].map(b=>Math.round(b*K()));
function openBJ(){if(!bj)bj={st:'bet',bet:0,p:[],d:[],msg:'The robot dealer shuffles. "Place your bet."'};renderBJ()}
function renderBJ(){const B=bj,cd=(c,hid)=>hid?'<span class="pc back"></span>':`<span class="pc${c.s=='♥'||c.s=='♦'?' red':''}">${c.r}${c.s}</span>`;
 let h=`<h2>Blackjack</h2><p class="note">Cash: ${money(st.cash)} · dealer stands on 17 · blackjack pays 3 to 2</p>`;
 if(B.p.length)h+=`<p class="note">Dealer${B.st=='play'?'':` (${hv(B.d)})`}</p><div class="hand">${B.d.map((c,i)=>cd(c,B.st=='play'&&i==1)).join('')}</div><p class="note">You (${hv(B.p)}) · bet ${money(B.bet)}</p><div class="hand">${B.p.map(c=>cd(c)).join('')}</div>`;
 h+=`<p>${esc(B.msg)}</p><div class="btns">`;
 if(B.st=='play')h+=`<button class="on" data-a="bj:hit">Hit</button><button data-a="bj:stand">Stand</button>${B.p.length==2&&st.cash>=B.bet?'<button data-a="bj:double">Double</button>':''}`;
 else h+=bets().map(b=>`<button data-a="bj:bet${b}"${st.cash<b?' disabled':''}>Bet ${money(b)}</button>`).join('')+`<button class="ghost" data-a="bj:leave">Leave table</button>`;
 ovOpen(h+'</div>')}
function bjAct(p){const B=bj;if(!B)return;if(p=='leave'){bj=null;return ovClose()}
 if(p.startsWith('bet')){if(B.st=='play')return;const b=+p.slice(3);if(st.cash<b)return;st.cash-=b;Object.assign(B,{bet:b,p:[dealC(),dealC()],d:[dealC(),dealC()],st:'play',msg:'Hit or stand?'});beep(660,.05);const pb=hv(B.p)==21,db=hv(B.d)==21;if(pb||db)return bjEnd(pb&&!db?'bj':pb&&db?'push':'lose');return renderBJ()}
 if(B.st!='play')return;
 if(p=='hit'){B.p.push(dealC());beep(700,.03);if(hv(B.p)>21)return bjEnd('bust');if(hv(B.p)==21)return bjDealer();return renderBJ()}
 if(p=='double'){if(st.cash<B.bet)return;st.cash-=B.bet;B.bet*=2;B.p.push(dealC());if(hv(B.p)>21)return bjEnd('bust');return bjDealer()}
 if(p=='stand')return bjDealer()}
function bjDealer(){const B=bj;while(hv(B.d)<17)B.d.push(dealC());const a=hv(B.p),d=hv(B.d);bjEnd(d>21||a>d?'win':a==d?'push':'lose')}
function bjEnd(r){const B=bj;B.st='done';const w=r=='bj'?B.bet*2.5:r=='win'?B.bet*2:r=='push'?B.bet:0;st.cash+=w;
 B.msg={bj:`Blackjack! You win ${money(w-B.bet)}.`,win:`You win ${money(w-B.bet)}.`,push:'Push. You get your bet back.',lose:`Dealer wins. You lose ${money(B.bet)}.`,bust:`Bust! You lose ${money(B.bet)}.`}[r]+' '+(w>B.bet?pick(['The mobsters at the poker table slow-clap.','The dealer\'s eyes flicker red.','"Lucky night, huh?" says a guard.']):w<B.bet?pick(['"The house thanks you," the dealer beeps.','Somebody at the poker table chuckles.','The boss raises his glass at you.']):'');
 if(w>B.bet){beep(784,.1);beep(1047,.15,.1)}else if(w<B.bet)beep(196,.25);renderBJ()}
/* ---------- fox-head DJ booth ---------- */
const djN=()=>(!st.djName||st.djName=='DJ Fennec')?'DJ Fox':st.djName;
function foxDJ(x,y){const bt=Math.sin(tP*Math.PI*2*2)>.2?1:0,hy=y-bt,O='#e8701a',D='#a8480a',W='#fff4e8';
 person(x,y,{kind:'human',style:'none',hair:'#1c1c24',skin:'#f1c27d',shirt:'#24242e',pants:'#141418'});
 R(x-3,y-9,6,1,'#3a3a48');Rf(x-1,y-8,2,3,'#3a3a48');
 R(x-3,hy-17,7,7,O);R(x-4,hy-15,9,4,O);R(x-2,hy-11,5,2,W);R(x-1,hy-10,3,1,W);R(x,hy-11,1,1,'#111');Rf(x-3,hy-17,7,T,'rgba(255,255,255,.3)');Rf(x+3,hy-16,1,5,D);
 R(x-3,hy-19,2,2,O);R(x-3,hy-20,1,1,O);R(x+2,hy-19,2,2,O);R(x+3,hy-20,1,1,O);R(x-2,hy-18,1,1,'#3a1a0a');R(x+2,hy-18,1,1,'#3a1a0a');
 const ec=(tP*2|0)%4?'#4ff3ff':'#ff4fd8';R(x-2,hy-14,1,1,ec);R(x+2,hy-14,1,1,ec);Rf(x-2-T,hy-14-T,1+T*2,1+T*2,ec+'55');Rf(x+2-T,hy-14-T,1+T*2,1+T*2,ec+'55');
 Rf(x-4,hy-18,9,T*2,'#1a1a1a');R(x-5,hy-15,2,3,'#1a1a1a');R(x+4,hy-15,2,3,'#1a1a1a');Rf(x-5,hy-14,T,1,'#ff4fd8');Rf(x+6-T,hy-14,T,1,'#ff4fd8');
 const sc=Math.sin(tP*9)*1.5,arm=(x0,y0,x1,y1)=>{const n=Math.ceil(Math.hypot(x1-x0,y1-y0)*SC)+1;for(let i=0;i<=n;i++){const t=i/n;Rf(x0+(x1-x0)*t-T,y0+(y1-y0)*t-T,1,1,i>n-3?'#f1c27d':'#24242e')}};
 arm(x-3,y-8,x-8+sc,y-11);arm(x+3,y-8,x+3,y-11)}
function djBooth(){const x=27,y=109;R(x+1,y+3,32,16,'#141824');R(x,y,34,3,'#2a3446');Rf(x,y,34,T,'#9aa6b8');Rf(x+1,y+3,32,T*2,'rgba(0,0,0,.4)');
 for(let k=0;k<15;k++)Rf(x+3+k*2,y+15,1.33,1,`hsl(${(k*24+tP*180)%360},100%,60%)`);
 cx.font='3px "Press Start 2P",monospace';cx.textAlign='center';cx.textBaseline='middle';cx.fillStyle='#ffb24f';cx.fillText(djN().toUpperCase().slice(0,12),x+17,y+9.3);
 for(const [px,c] of [[x+8,'#ff4fd8'],[x+26,'#4ff3ff']]){R(px-5,y-1,10,2,'#1c2232');cx.fillStyle='#0c0c10';cx.beginPath();cx.ellipse(px,y,4.2,1.4,0,0,7);cx.fill();cx.fillStyle=c;cx.beginPath();cx.ellipse(px,y,1.2,.45,0,0,7);cx.fill();
  const a=tP*7;Rf(px+Math.cos(a)*3-T,y+Math.sin(a)*1-T/2,T*2,T,'rgba(255,255,255,.7)');Rf(px+3,y-1.5,T,1.5,'#c8d0dc')}
 R(x+15,y-1,4,2,'#3a4458');for(let k=0;k<3;k++)Rf(x+15.33+k*1.2,y-.7,T*2,T*2,['#5dff9a','#ffe24f','#ff4f6a'][k]);
 R(x+14,y-5,6,4,'#9aa6b8');Rf(x+14,y-5,6,T,'#e8f4ff');Rf(x+16.5,y-3.5,1,1,'#4ff3ff')}
let feedT=0;
function feederBot(){if(feedT>0)feedT-=1/60;const x=26,y=139,a=feedT>0?Math.sin(tP*14):0;R(x-3,y-6,7,5,'#9aa6b8');R(x-2,y-5,5,2,'#141824');Rf(x-1,y-5+T,1,1,'#5dff9a');Rf(x+1,y-5+T,1,1,'#5dff9a');R(x-2,y-1,2,1,'#333');R(x+1,y-1,2,1,'#333');R(x,y-8,1,2,'#9aa6b8');R(x,y-9,1,1,feedT>0?'#ff4fd8':'#4ff3ff');Rf(x-5,y-4+a,2,T*2,'#9aa6b8')}

/* ---------- decor ---------- */
const DECOR=[{id:'era',nm:'Follow the era'},{id:'navy',nm:'Neon Navy',...ERA[0],pat:0},{id:'synth',nm:'Pink Synth',...ERA[1],pat:1},{id:'grid',nm:'Holo Grid',...ERA[2],pat:2},{id:'noir',nm:'Circuit Noir',...ERA[3],pat:3},
 {id:'wood',nm:'Retro Wood',w:'#3a2414',l:'#5a3a20',n:'#ffb24f',f:['#4a2e18','#3e2614'],pat:0},{id:'jungle',nm:'Jungle',w:'#0e2a1a',l:'#1e4a2a',n:'#5dff9a',f:['#16301e','#122818'],pat:1},{id:'gold',nm:'Gold Lounge',w:'#1a1408',l:'#5a4818',n:'#ffd27a',f:['#2a2010','#221a0c'],pat:2},{id:'ice',nm:'Ice Palace',w:'#1a2a3a',l:'#4a6a8a',n:'#e8f4ff',f:['#2a3a4a','#22303e'],pat:2}];
function decorPick(y){const e=y<2075?0:y<2080?1:y<2085?2:3,d=st.up.decor&&DECOR.find(q=>q.id==st.decor);return d&&d.w?[d.pat,d]:[e,ERA[e]]}

/* ---------- aliens ---------- */
function alienBody(o,x,y,s){const sk='#a8ff9a',dk='#6ac85a',su='#2a3a4a';
 R(x-1,y-3,1,3-s,sk);R(x+1,y-3,1,2+s,sk);R(x-2,y-7,4,4,su);Rf(x-2,y-7,4,T,'rgba(255,255,255,.2)');R(x-3,y-7,1,3,sk);R(x+2,y-7,1,3,sk);
 R(x-3,y-12,6,4,sk);R(x-2,y-13,4,1,sk);R(x-1,y-8,2,1,sk);Rf(x-3,y-12,6,T,'rgba(255,255,255,.4)');
 R(x-2,y-11,2,1,'#05060c');R(x+1,y-11,2,1,'#05060c');Rf(x-2+T,y-11,T,T,'#e8fff0');Rf(x+1+T,y-11,T,T,'#e8fff0');
 R(x-2,y-14,1,1,dk);R(x+1,y-14,1,1,dk);Rf(x-2,y-14.67,1,T*2,'#e8fff0');Rf(x+1,y-14.67,1,T*2,'#e8fff0')}

/* ---------- the robbery ---------- */
let robber=null;
function startRobbery(){st.flags.robbed=1;if(walkOn){if(pl.ride)dismount();scene='in';Object.assign(pl,{x:REG.x,y:REG.y,path:[],pend:null});toast('Your implant buzzes: something is wrong at the shop. You rush back behind the counter.')}
 pl.seat=null;robber={x:238,y:96,st:'in',t:0};paused=false}
function updRobber(dt){if(!robber||modal)return;const r=robber;r.t+=dt;
 if(r.st=='in'){const dx=72-r.x,dy=104-r.y,d=Math.hypot(dx,dy),v=26*dt;if(d<=v){r.st='wait';robEvent()}else{r.x+=dx/d*v;r.y+=dy/d*v}}
 else if(r.st=='down'&&r.t>2.2&&!r.cop){r.cop={x:250,y:70}}
 else if(r.st=='flee'){r.x+=60*dt;if(r.x>250)robber=null}
 if(r.cop){const c=r.cop,dx=r.x-c.x,dy=(r.y-14)-c.y,d=Math.hypot(dx,dy);if(!r.lift){if(d<1.5)r.lift=1;else{c.x+=dx/d*40*dt;c.y+=dy/d*40*dt}}else{c.x+=50*dt;c.y-=14*dt;r.x=c.x;r.y=c.y+14;if(c.x>262)robber=null}}
 if(r.flash>0)r.flash-=dt}
function drawRobber(){const r=robber,x=Math.round(r.x),y=Math.round(r.y);
 if(r.st=='down'&&!r.lift){R(x-8,y-3,12,3,'#1c1c24');R(x+4,y-4,4,4,'#141418');Rf(x+4,y-3,1,1,'#f1c27d');for(let i=0;i<3;i++)Rf(x+3+Math.cos(tP*4+i*2)*3,y-8+Math.sin(tP*4+i*2),1,1,'#ffe24f')}
 else{person(x,y,{kind:'human',style:'none',hair:'#141418',skin:'#141418',shirt:'#1c1c24',pants:'#2a2a34',moving:r.st=='in'||r.st=='flee',walk:r.t});Rf(x-1,y-12,1,1,'#fff');Rf(x+1,y-12,1,1,'#fff');if(r.st!='flee'){R(x-6,y-9,3,1,'#555');R(x-6,y-8,1,1,'#555')}}
 if(r.cop){const c=r.cop;R(c.x-5,c.y,10,3,'#2a3a6a');R(c.x-3,c.y+1,6,1,(tP*8|0)%2?'#ff3a3a':'#3a6aff');R(c.x-7,c.y-1,4,1,'#ddd');R(c.x+3,c.y-1,4,1,'#ddd');if(r.lift)R(c.x,c.y+3,1,10,'#9aa6b8')}
 if(r.flash>0){glyph('+',36,84,'#ffe24f');R(33,86,3,1,'#ff8a3d');cx.strokeStyle='rgba(255,240,180,.9)';cx.lineWidth=T;cx.beginPath();cx.moveTo(34,87);cx.lineTo(x,y-8);cx.stroke()}}
function robEvent(){const take=Math.round(Math.min(Math.max(0,st.cash)*.3,2500*K())),o=[];
 if(st.up.gun)o.push({l:'Grab the pistol from under the counter and shoot',f:()=>{robber.st='down';robber.t=0;robber.flash=.25;beep(90,.25);beep(60,.3,.05);const bounty=Math.round(500*K());st.cash+=bounty;st.rep=Math.min(100,st.rep+6);return`BANG! The robber drops. A police drone hauls him off, and there's a ${money(bounty)} reward. The newsfeeds call you a hero. +6 rep.`}});
 if(st.staff.guard)o.push({l:'Signal your security mech',f:()=>{robber.st='down';robber.t=0;st.rep=Math.min(100,st.rep+3);return'Your security mech tackles him. Police are on the way. +3 rep.'}});
 o.push({l:`Hand over the cash (${money(take)})`,f:()=>{st.cash-=take;robber.st='flee';robber.t=0;return`He grabs ${money(take)} and runs out into the rain.`}});
 if(!st.up.gun&&!st.staff.guard)o.push({l:'Refuse and stare him down',f:()=>{robber.st='flee';robber.t=0;if(Math.random()<.5)return'He loses his nerve and bolts. You\'re shaking, but the till is safe. (Maybe buy a pistol in the Shop tab.)';const id=st.slots.find(q=>q&&st.stock[q]>15);if(id)st.stock[id]-=15;return`He shoves you, grabs an armful of records and runs.`}});
 queueEv({t:'Robbery!',x:'A man in a ski mask walks up to the counter and pulls a gun. "The cash. Now. Nobody gets hurt."',o})}
/* ---------- bike lane: skaters, crashes and fires ---------- */
let fires=[],crashT=4+Math.random()*12,shakeT=0;
// Walking in the bike lane, anyone can hit you; riding, only head-on traffic can.
function laneCollide(dt){if(!walkOn||pl.drive||scene!='out')return;pl.grace=Math.max(0,(pl.grace||0)-dt);if(pl.grace>0||pl.y<124)return;const dir=pl.ride?(pl.face==2?-1:1):0;
 const b=bikes.find(b=>!b.crash&&Math.abs(b.x-pl.x)<6&&(dir==0||b.d!=dir));if(!b)return;Object.assign(b,{crash:1,ct:0,rx:b.x,ry:127,vx:-b.d*16,vy:-30});
 if(pl.ride)dismount();Object.assign(pl,{path:[],pend:null,dance:0,moving:false,y:120,stun:1.2,grace:3.5});shakeT=.25;beep(160,.08);beep(110,.1,.06);
 toast(pick(['Ouch! You collided with a cyclist.','WHAM. Watch the bike lane!','You and a rider go down in a heap. Sorry!','"Hey! Bike lane!" Somebody\'s having a bad day.']),1)}
function laneSim(dt){laneCollide(dt);if(!st.done['crash'+st.m]&&(crashT-=dt)<=0){crashT=4+Math.random()*12;const vis=bikes.filter(b=>!b.crash&&Math.abs(b.x-(camX+128))<115);if(vis.length){const b=pick(vis);Object.assign(b,{crash:1,ct:0,rx:b.x,ry:127,vx:b.d*22,vy:-34});st.done['crash'+st.m]=1;beep(160,.08);beep(110,.1,.06)}}
 for(const b of bikes)if(b.crash){b.ct+=dt;if(b.ry<121||b.vy<0){b.rx+=b.vx*dt;b.vy+=95*dt;b.ry+=b.vy*dt;if(b.ry>=121&&b.vy>0){b.ry=121;b.vy=0}}if(b.ct>3.2&&!b.off){b.off=1;strl.push({...b.look,x:b.rx,y:121,d:-b.d,v:9,shop:false,walk:0,moving:true})}}
 for(const f of fires)f.t+=dt;fires=fires.filter(f=>f.t<3.6)}
function drawLane(b){const x=Math.round(b.x);
 if(b.crash){R(x-5,131,4,2,'#1a1a1a');R(x+2,130,3,3,'#1a1a1a');R(x-3,129,6,1,'#444');
  if(!b.off){if(b.ry<121||b.vy<0){cx.save();cx.translate(b.rx,b.ry-6);cx.rotate(b.ct*9*b.d);person(0,6,{...b.look,spr:undefined});cx.restore()}else{person(b.rx,b.ry,{...b.look,spr:undefined});for(let i=0;i<3;i++)glyph('+',Math.round(b.rx-1+Math.cos(tP*5+i*2.1)*4),Math.round(b.ry-21+Math.sin(tP*5+i*2.1)*1.5),'#ffe24f')}}return}
 if(b.kind=='skate'){const push=(tP*1.4+b.x*.05)%1<.3,sf=b.d>0?1:-1;skateboard(x,132,b.c);person(x,push?130:129,{...b.look,moving:push,walk:tP,face:sf>0?3:2});if(push)R(x-sf*4,131,2,1,'#222')}
 else{const f=b.d>0?1:-1,bob=Math.round(Math.abs(Math.sin(tP*9+b.x*.1))*.6);cycle(x,132,f,b.c);person(x-f,127-bob,{...b.look,spr:b.look.spr,moving:false,face:f>0?3:2});R(x+3*f-(f<0?1:0),120-bob,2,1,'#9aa6b8')}}
function cycle(x,y,f,col){Rf(x-8,y-T,16,1+T,'rgba(0,0,0,.35)');for(const dx of [-5,5]){const wx=x+dx*f;cx.strokeStyle='#111';cx.lineWidth=1;cx.beginPath();cx.arc(wx,y-3,2.6,0,7);cx.stroke();cx.strokeStyle='#9aa6b8';cx.lineWidth=T;const a=tP*10*f;for(let k=0;k<2;k++){const q=a+k*Math.PI/2;cx.beginPath();cx.moveTo(wx+Math.cos(q)*2,y-3+Math.sin(q)*2);cx.lineTo(wx-Math.cos(q)*2,y-3-Math.sin(q)*2);cx.stroke()}}
 cx.strokeStyle=col;cx.lineWidth=.7;cx.beginPath();cx.moveTo(x-5*f,y-3);cx.lineTo(x-f,y-8);cx.lineTo(x+4*f,y-8);cx.lineTo(x+5*f,y-3);cx.moveTo(x-f,y-8);cx.lineTo(x,y-3);cx.stroke();R(x-3*f-(f<0?2:0),y-9,3,1,'#111')}
let birds=[],birdT=6;
function birdSim(dt){if((birdT-=dt)<=0){birdT=10+Math.random()*18;const d=Math.random()<.5?1:-1,n=3+(Math.random()*4|0),fl=[];for(let i=0;i<n;i++)fl.push([-i*5*d+Math.random()*2-1,(i%2)*3+i*1.2+Math.random()*2-1]);birds.push({x:d>0?-20:276,y:8+Math.random()*26,d,v:20+Math.random()*12,fl,ph:Math.random()*6})}
 for(const b of birds){b.x+=b.d*b.v*dt;b.y+=Math.sin(tP*.8+b.ph)*2*dt}birds=birds.filter(b=>b.x>-60&&b.x<320)}
function drawBirds(night){const c=night?'#2a2a44':'#1a1a2a';for(const b of birds)b.fl.forEach(([ox,oy],i)=>{const x=Math.round(b.x+ox),y=Math.round(b.y+oy),up=((tP*7+i*1.7+b.ph)|0)%2==0;R(x,y,1,1,c);if(up){R(x-2,y-1,2,1,c);R(x+1,y-1,2,1,c)}else{R(x-2,y+1,2,1,c);R(x+1,y+1,2,1,c);R(x-1,y,1,1,c);R(x+1,y,1,1,c)}})}
function drawFire(f){const t=f.t,x=f.x,I=Math.max(0,1-t/3.6);
 cx.save();cx.globalCompositeOperation='lighter';if(t<.5){glow(x,126,10+t*90,'rgba(255,220,100,A)',1-t/.5);glow(x,126,6+t*40,'rgba(255,255,220,A)',1-t/.5)}glow(x,124,30,'rgba(255,110,30,A)',.45*I);cx.restore();
 if(t<.6)for(let i=0;i<12;i++){const a=i*0.52,r=t*60;Rf(x+Math.cos(a)*r,126-Math.abs(Math.sin(a))*r*.8,1,1,['#ffd24f','#ff8a1a','#fff'][i%3])}
 for(let i=0;i<16;i++){const fx=x-10+i*1.3+Math.sin(tP*22+i)*.8,hh=(6+((i*37+(tP*28|0))%7))*I*(1-Math.abs(i-7.5)/10);Rf(fx,131-hh,1.5,hh,['#ff3a1a','#ff8a1a','#ffd24f'][(i+(tP*12|0))%3])}
 for(let i=0;i<7;i++){const q=(t*.7+i/7)%1;cx.fillStyle=`rgba(35,35,40,${(.6*(1-q)*I).toFixed(2)})`;cx.beginPath();cx.arc(x+Math.sin(i*2+t*2)*4,120-q*40,3+q*8,0,7);cx.fill()}}

/* ---------- red light district ---------- */
function rldFront(x,w,i,c,night){R(x+1,82,w-2,17,c);const n=w>=36?2:1,ww=n==2?(w-10)/2:w-8;
 for(let k=0;k<n;k++){const wx=Math.round(x+3+k*(ww+3)),fl=(tP*1.3+i+k)%7<.15;R(wx-1,84,ww+2,15,'#2a0a10');R(wx,85,ww,13,fl?'#5a0a14':'#c8102e');Rf(wx,85,ww,13,'rgba(255,60,90,.35)');R(wx,85,2,13,'#6a0814');R(wx+ww-2,85,2,13,'#6a0814');Rf(wx-1,84,ww+2,T,'#ff4a6a');Rf(wx-1,99-T,ww+2,T,'#ff4a6a');SIGNS.push([wx+ww/2,91,'rgba(255,40,70,A)'])}
 if(i%2==0){R(x+w-6,74,1,4,'#2a2a32');R(x+w-8,78,5,5,'#c8102e');Rf(x+w-8,78,5,T,'#ff8aa0');SIGNS.push([x+w-5,80,'rgba(255,40,70,A)'])}}

/* ---------- fishing ---------- */
let fishing=null;
const FISH=[['an old boot',0,10],['a canal herring',8,30],['a neon eel',20,22],['a mutant carp',35,18],['a robo-pike',60,12],['a lost VR headset',40,5],['a GOLDEN KOI',250,3]];
function startFish(){fishing={st:'wait',t:2+Math.random()*5,bx:Math.max(8,Math.min(SW-8,pl.x+(pl.face==2?-8:8)))};toast('You cast your line into the canal.',1);tipUI()}
function fishSim(dt){if(!fishing)return;fishing.t-=dt;if(fishing.st=='wait'&&fishing.t<=0){fishing.st='bite';fishing.t=1.3;beep(1500,.05);beep(1800,.05,.07);tipUI()}else if(fishing.st=='bite'&&fishing.t<=0){fishing.st='wait';fishing.t=3+Math.random()*5;toast('It got away...',1);tipUI()}}
function catchFish(){const tot=FISH.reduce((a,f)=>a+f[2],0);let r=Math.random()*tot,f=FISH[0];for(const q of FISH){r-=q[2];if(r<=0){f=q;break}}
 const v=Math.round(f[1]*K());st.cash+=v;st.fishN=(st.fishN||0)+1;fishAnim={t0:tP,x0:fishing.bx,x1:pl.x+(fishing.bx<pl.x?-3:3),y1:pl.y-10,n:f[0],v};
 toast(v?`You caught ${f[0]}! Sold on the spot for ${money(v)}.`:`You caught ${f[0]}. Nobody wants to buy it.`,1);beep(v>100?1047:784,.1);if(v>100)beep(1319,.15,.1);
 fishing={st:'wait',t:3+Math.random()*5,bx:fishing.bx};tipUI()}
let fishAnim=null;
const FLOOK={'an old boot':'#6a4424','a canal herring':'#c8d0dc','a neon eel':'#4ff3ff','a mutant carp':'#ff8a3d','a robo-pike':'#9aa6b8','a lost VR headset':'#2a2a34','a GOLDEN KOI':'#ffd24f'};
function drawCatch(n,x,y,dir){x=Math.round(x);y=Math.round(y);const c=FLOOK[n]||'#c8d0dc',fl=(tP*14|0)%2;
 if(n=='an old boot'){R(x-2,y-3,3,4,c);R(x-2,y,6,2,c);R(x-2,y+1,6,1,'#3a2414');Rf(x-2,y-3,3,T,'rgba(255,255,255,.3)');return}
 if(n=='a lost VR headset'){R(x-3,y-1,7,3,c);R(x-2,y,2,1,'#4ff3ff');R(x+1,y,2,1,'#4ff3ff');R(x-4,y,1,1,'#555');R(x+4,y,1,1,'#555');return}
 const L=n=='a neon eel'?7:n=='a robo-pike'?6:4,h=n=='a neon eel'?1:2,P=(dx,dy,w,hh,col)=>R(dir>0?x+dx:x-dx-w+1,y+dy,w,hh,col);
 P(-L/2|0,-1,L,h+1,c);P((L/2|0),0,1,1,'#05060c');P(-(L/2|0)-2,fl?-2:0,2,2,c);P(-(L/2|0)-1,-1,1,h+1,c);if(n=='a GOLDEN KOI'){P(-1,-1,1,1,'#ff3a1a');P(1,1,1,1,'#ff3a1a')}if(n=='a robo-pike')P(-1,-2,2,1,'#ff3a3a');
 Rf(x-1,y-1,2,T,'rgba(255,255,255,.5)')}
function drawFishAnim(){const a=fishAnim,t=(tP-a.t0)/1.1;if(t>=1){floats.push({x:a.x1,y:a.y1-2,t:a.v?'+'+a.v:'0',c:a.v?'#7dff6a':'#aaa',life:1.6,out:1});fishAnim=null;return}
 if(t<.35)for(let i=0;i<8;i++){const q=t/.35,ang=-Math.PI*(i+.5)/8;Rf(a.x0+Math.cos(ang)*q*7,140+Math.sin(ang)*q*8+q*q*6,T*2,T*2,`rgba(200,235,255,${(1-q).toFixed(2)})`)}
 const x=a.x0+(a.x1-a.x0)*t,y=140+(a.y1-140)*t-Math.sin(Math.PI*t)*12;drawCatch(a.n,x,y,a.x1>a.x0?1:-1)}
function drawFishing(){const f=fishing,dir=f.bx<pl.x?-1:1,hx=pl.x+dir*5,hy=pl.y-12,by=140+(f.st=='bite'?Math.round(Math.abs(Math.sin(tP*20))):0);
 cx.strokeStyle='#7a4a22';cx.lineWidth=.6;cx.beginPath();cx.moveTo(pl.x+dir*2,pl.y-6);cx.lineTo(hx,hy);cx.stroke();
 cx.strokeStyle='rgba(230,230,240,.75)';cx.lineWidth=T;cx.beginPath();cx.moveTo(hx,hy);cx.quadraticCurveTo((hx+f.bx)/2,by-3,f.bx,by);cx.stroke();
 if(f.st=='bite'){const a=tP*5,fx=f.bx+Math.cos(a)*3,fy=141.5+Math.sin(a)*.6;cx.fillStyle='rgba(10,20,30,.55)';cx.beginPath();cx.ellipse(fx,fy,2.6,.9,0,0,7);cx.fill()}
 R(f.bx-1,by-1,2,1,'#ff3a3a');R(f.bx-1,by,2,1,'#fff');const rr=(tP*1.5)%1;cx.strokeStyle=`rgba(255,255,255,${(.4*(1-rr)).toFixed(2)})`;cx.beginPath();cx.ellipse(f.bx,by+1,1+rr*5,(1+rr*5)*.35,0,0,7);cx.stroke();
 if(f.st=='bite')glyph('!',f.bx-1,by-10,'#ffe24f')}

/* ---------- houseboat ---------- */
const driveOK=(x,y)=>x>=PX0+61&&x<=SW-19&&y>=136&&y<=138,hbOK=(x,y)=>x>=10&&x<=246&&y>=104&&y<=140;
const hbBob=()=>Math.round(Math.sin(tP*1.4)*0.6);
function openHB(){ovOpen(`<h2>Your houseboat</h2><p>The <b>Groove II</b> bobs gently at its mooring.</p><div class="btns"><button class="on" data-a="hb:in">Go aboard</button><button data-a="hb:drive">Take the wheel</button><button class="ghost" data-a="close">Not now</button></div>`)}
function hbAct(p){ovClose();if(pl.ride)dismount();if(p=='in'){scene='hboat';Object.assign(pl,{x:228,y:122,path:[],pend:null});fishing=null;toast('You step aboard. Home sweet home.',1);return tipUI()}
 pl.drive=1;pl.x=(st.hbx||300)+21;pl.y=137;pl.path=[];fishing=null;toast('You take the wheel. The little engine putters to life.',1);beep(120,.2);tipUI()}
function stopDrive(){pl.drive=0;st.hbx=pl.x-21;pl.y=122;pl.path=[];toast('You moor the boat and hop onto the sidewalk.',1);tipUI()}
function leaveHB(){scene='out';Object.assign(pl,{x:st.hbx||300,y:122,path:[],pend:null});tipUI()}
function napHB(){st.mt=Math.min(MONTH-.5,st.mt+MONTH*.35);high=Math.min(high,2);toast('You nap in your bunk while the canal rocks you to sleep. Time flies.',1)}
function hbClick(px,py){if(!walkOn)return;
 if(px>224&&py>54&&py<106)return walkTo(240,118,{k:'hbexit'});
 if(px>=8&&px<=64&&py>=92&&py<=126)return walkTo(54,118,{k:'nap'});
 if(px>=74&&px<=106&&py>=78&&py<=106)return walkTo(90,110,{k:'rp'});
 if(px>=150&&px<=206&&py>=70&&py<=106)return walkTo(178,110,{k:'kit'});
 walkTo(px,py)}
function drawHB(x){x=Math.round(x);const night=(party?.93:st.mt/MONTH)>.72,mv=pl.drive&&pl.moving;
 R(x-34,137,64,7,'#1c2a4a');R(x+30,137,3,5,'#1c2a4a');R(x+33,137,2,3,'#1c2a4a');R(x-34,137,69,1,'#ff4fd8');R(x-32,143,62,1,'#0e1630');
 R(x-30,127,38,10,'#2a3446');R(x-32,126,42,1,'#9aa6b8');for(let k=0;k<4;k++)R(x-27+k*8,130,5,4,night?'#ffd27a':'#7fa8c0');R(x+3,129,4,8,'#ff4fd8');Rf(x+6,133,T*2,T*2,'#ffd27a');
 [[x-24,'#ff4f6a'],[x-14,'#ffe24f'],[x-4,'#c6ff4f']].forEach(([px,c])=>{R(px,123,3,3,'#3a8a4a');R(px,122,2,1,c)});
 cx.font='2px "Press Start 2P",monospace';cx.textAlign='center';cx.textBaseline='middle';cx.fillStyle='#ffd1f4';cx.fillText('GROOVE II',x-12,140.3);
 R(x+9,136,24,1,'#5a4028');R(x+27,131,1,6,'#9aa6b8');
 if(pl.drive){person(pl.x,137,{...OWN,face:3,moving:false});if(mv){const w=(tP*2)%1;cx.strokeStyle=`rgba(255,255,255,${(.45*(1-w)).toFixed(2)})`;cx.lineWidth=T;cx.beginPath();cx.moveTo(x-34-w*12,141);cx.lineTo(x-34,141);cx.moveTo(x-34-w*8,143);cx.lineTo(x-34,143);cx.stroke()}}
 R(x+8,133,26,4,'#1c2a4a');R(x+8,133,26,T*3,'#9aa6b8');disc(x+16,135,'#ff4fd8',1.6);
 const a=mv?(pl.path.length&&pl.path[0].x<pl.x?-tP*4:tP*4):0;cx.strokeStyle='#c8a040';cx.lineWidth=.6;cx.beginPath();cx.arc(x+27,129,2.8,0,7);cx.stroke();for(let k=0;k<6;k++){const q=a+k*Math.PI/3;Rf(x+27+Math.cos(q)*3.4-T/2,129+Math.sin(q)*3.4-T/2,T*1.5,T*1.5,'#c8a040');cx.beginPath();cx.moveTo(x+27,129);cx.lineTo(x+27+Math.cos(q)*2.8,129+Math.sin(q)*2.8);cx.stroke()}Rf(x+26.5,128.5,1,1,'#ffd27a');
 if(night){cx.save();cx.globalCompositeOperation='lighter';glow(x-12,132,26,'rgba(255,210,122,A)',.18);cx.restore()}}

function drawHBInside(){const b=hbBob();cx.save();cx.translate(0,b);
 R(0,-2,256,104,'#4a2e1c');for(let yy=0;yy<102;yy+=6){R(0,yy,256,1,'#3a2214');for(let x=(yy*7)%40;x<256;x+=40)R(x,yy,1,6,'#3a2214')}
 R(0,100,256,46,'#6a4428');for(let x=0;x<256;x+=10)R(x,100,1,46,'#5a3820');
 for(const px of [52,128,204]){cx.save();cx.beginPath();cx.arc(px,42,13,0,7);cx.clip();canalView(px-14,28,28,28,party?.93:st.mt/MONTH);cx.restore();cx.strokeStyle='#c8a040';cx.lineWidth=2;cx.beginPath();cx.arc(px,42,13,0,7);cx.stroke();for(let k=0;k<8;k++){const a=k*Math.PI/4;Rf(px+Math.cos(a)*13.4-T,42+Math.sin(a)*13.4-T,T*2,T*2,'#8a6a20')}}
 cx.fillStyle='#7a1a3a';cx.beginPath();cx.ellipse(128,124,46,10,0,0,7);cx.fill();cx.fillStyle='#a8325a';cx.beginPath();cx.ellipse(128,124,38,7,0,0,7);cx.fill();
 R(8,104,56,14,'#3a2214');R(10,98,52,10,'#e8e4dc');R(10,98,16,6,'#fff');R(26,100,36,8,'#ff4fd8');for(let k=0;k<36;k+=6)R(26+k,100,3,8,'#c83aa8');
 R(76,94,30,12,'#3a2214');R(78,92,26,3,'#5a3820');disc(91,92,'#4ff3ff',4);if(music){cx.strokeStyle='#ddd';cx.lineWidth=T;cx.beginPath();cx.moveTo(100,89);cx.lineTo(93,91.5);cx.stroke();for(let i=0;i<2;i++)glyph('n',(86+i*8+Math.sin(tP*2+i)*3)|0,(80-((tP*10+i*7)%14))|0,['#ff4fd8','#4ff3ff'][i])}
 R(150,78,22,28,'#c8d0dc');R(151,79,20,12,'#e8eef4');R(168,84,1,4,'#888');R(174,90,30,16,'#5a3820');R(176,88,26,3,'#2a2a32');R(180,86,4,2,'#888');R(190,86,4,2,'#888');Rf(181,84,2,1,'rgba(255,255,255,.6)');
 R(110,94,8,12,'#3a8a4a');R(112,90,4,4,'#4aa85a');R(109,106,10,2,'#7a4a22');
 R(228,54,20,52,'#2a1a10');R(230,56,16,50,'#7a4a22');R(237,56,T,50,'#2a1a10');Rf(232,80,T*2,2,'#c8a040');cx.font='3px "Press Start 2P",monospace';cx.textAlign='center';cx.fillStyle='#ffd27a';cx.fillText('DECK',238,50);
 R(120,0,1,8,'#888');R(116,8,9,4,'#ffd27a');
 if(walkOn)hero(pl.x,pl.y,pl.moving?pl.face:0);
 cx.save();cx.globalCompositeOperation='lighter';glow(120,14,46,'rgba(255,210,122,A)',.18);glow(128,42,60,'rgba(120,200,255,A)',.05);cx.restore();cx.restore();
 const v=cx.createRadialGradient(128,80,60,128,80,170);v.addColorStop(0,'rgba(0,0,10,0)');v.addColorStop(1,'rgba(0,0,10,.35)');cx.fillStyle=v;cx.fillRect(0,0,256,144);
 cx.fillStyle='rgba(0,0,0,.10)';for(let yy=T*2;yy<144;yy+=1)cx.fillRect(0,yy,256,T)}

/* ---------- romance ---------- */
const DLG=window.GT_DIALOGUE||{stages:[],characters:[]};
const romNPCs=()=>DLG.characters.map(c=>({...c,x:c.x+Math.sin(tP*.25+c.x)*6}));
function romAt(wx,py){return romNPCs().find(n=>Math.abs(n.x-wx)<7&&py>n.y-18&&py<n.y+3)}
const romS=id=>{st.rom=st.rom||{};return st.rom[id]||(st.rom[id]={a:0,chatM:-1,giftM:-1,dateM:-1})};
const romStage=r=>r.partner?5:r.dating?4:r.a>=55?3:r.a>=35?2:r.a>=15?1:0;
function romV(){if(!st.rom)return 0;let v=0;for(const k in st.rom){const r=st.rom[k];v+=r.partner?4:r.dating?2:0}return v}
function drawRom(n){const r=romS(n.id),sg=romStage(r),dx=Math.cos(tP*.25+n.x)*6;person(n.x,n.y,{...n.look,moving:Math.abs(dx)>3,walk:tP,face:dx>0?3:2});
 if(sg>=3){const hy=n.y-22-Math.round(Math.sin(tP*3));glyph('h',Math.round(n.x)-1,hy,sg>=5?'#ff4fd8':'#ff6a8a')}else if((tP*.8+n.x)%4<.6)glyph('?',Math.round(n.x)-1,n.y-22,'#ffe24f')}
let romQ=null;
function hearts(a){let h='';for(let i=0;i<10;i++)h+=`<span style="color:${i<a/10?'#ff4fd8':'#2a3556'}">♥</span>`;return h}
function openRom(id){const c=DLG.characters.find(q=>q.id==id),r=romS(id),sg=romStage(r),k=K(),lg=st.slots.includes(c.likes)&&(st.stock[c.likes]||0)>0;
 ovOpen(`<h2>${esc(c.name)}</h2><p class="note">${esc(c.role)} · ${DLG.stages[sg]||''} · ${hearts(r.a)}</p><p>${esc(pick(c.lines[sg]))}</p><div class="btns" style="flex-direction:column">
 <button data-a="rom:chat:${id}"${r.chatM==st.m?' disabled':''}>Chat${r.chatM==st.m?' (you talked this month)':''}</button>
 <button data-a="rom:gift:${id}"${r.giftM==st.m||!lg?' disabled':''}>Give a record: ${GI[c.likes].n}${lg?'':' (stock it first)'}</button>
 <button data-a="rom:flow:${id}"${r.giftM==st.m||st.cash<20*k?' disabled':''}>Give flowers (${money(20*k)})</button>
 ${sg>=3?`<button data-a="rom:date:${id}"${r.dateM==st.m?' disabled':''}>Ask on a date${r.dateM==st.m?' (already this month)':''}</button>`:''}
 ${r.dating&&!r.partner&&r.a>=95?`<button class="on" data-a="rom:ask:${id}">Ask to be partners</button>`:''}
 <button class="ghost" data-a="close">Say goodbye</button></div>`)}
function romAct(p){const [what,id,x]=p.split(':'),c=DLG.characters.find(q=>q.id==id),r=romS(id),k=K(),bump=v=>{r.a=Math.max(0,Math.min(100,r.a+v))};
 if(what=='chat'){const qi=Math.floor(Math.random()*c.chats.length);romQ={id,qi};const q=c.chats[qi];return ovOpen(`<h2>${esc(c.name)}</h2><p>${esc(q.q)}</p><div class="btns" style="flex-direction:column">${q.a.map((a,i)=>`<button data-a="rom:ans:${id}:${i}">${esc(a[0])}</button>`).join('')}</div>`)}
 if(what=='ans'){const q=c.chats[romQ.qi],a=q.a[+x];r.chatM=st.m;const before=romStage(r);bump(a[1]);ovClose();toast(`${c.name}: ${a[2]} ${a[1]>0?'(♥+)':a[1]<0?'(♥-)':''}`,1);if(romStage(r)>before)toast(`You and ${c.name} are now: ${DLG.stages[romStage(r)]}.`);return}
 if(what=='gift'){if(!(st.stock[c.likes]>0))return;st.stock[c.likes]--;r.giftM=st.m;bump(12);ovClose();return toast(`${c.name} hugs the ${GI[c.likes].n} record. "How did you KNOW?" (♥+)`,1)}
 if(what=='flow'){if(st.cash<20*k)return;st.cash-=20*k;r.giftM=st.m;bump(6);ovClose();return toast(`${c.name} smiles at the flowers. (♥+)`,1)}
 if(what=='date'){const o=[['cafe','Coffee at the Green Canal',30],['casino','A night at the Lucky 7',100]];if(st.up.hboat)o.push(['boat','A sunset cruise on your houseboat',0]);
  return ovOpen(`<h2>A date with ${esc(c.name)}</h2><p>Where would you like to go?</p><div class="btns" style="flex-direction:column">${o.map(([d,l,cost])=>`<button data-a="rom:go:${id}:${d}"${st.cash<cost*k?' disabled':''}>${l}${cost?` (${money(cost*k)})`:''}</button>`).join('')}<button class="ghost" data-a="close">Maybe later</button></div>`)}
 if(what=='go'){const cost={cafe:30,casino:100,boat:0}[x]*k;if(st.cash<cost)return;st.cash-=cost;r.dateM=st.m;bump(15);ovClose();toast(`${c.name}: ${c.dates[x]} (♥+)`,1);
  if(!r.dating&&r.a>=75){r.dating=1;toast(`${c.name} takes your hand. You're officially dating! (+2 vibe)`)}return}
 if(what=='ask'){r.partner=1;ovClose();beep(784,.1);beep(988,.1,.1);beep(1319,.2,.2);return toast(`${c.name} says YES. You're partners now! (+4 vibe, and the whole canal is talking about it)`)}}
/* ---------- slot machines ---------- */
const SLOTSYM=[['\u{1F352}',30],['\u{1F34B}',25],['\u{1F514}',20],['BAR',15],['7',10]],SLOTPAY={'\u{1F352}':5,'\u{1F34B}':8,'\u{1F514}':12,'BAR':25,'7':60};
let slot=null;
const slotBets=()=>[5,25,100].map(v=>Math.round(v*K()));
function rollSym(){let r=Math.random()*100;for(const [q,w] of SLOTSYM){r-=w;if(r<=0)return q}return SLOTSYM[0][0]}
function openSlots(){slot=slot||{r:['7','7','7'],msg:'Pull the lever!',spin:0};renderSlots()}
function renderSlots(){const S=slot;ovOpen(`<h2>Lucky 7 slots</h2><p class="note">Cash ${money(st.cash)} · three of a kind pays: \u{1F352} 5x, \u{1F34B} 8x, \u{1F514} 12x, BAR 25x, 7 60x · any two \u{1F352} pay 2x</p><div class="hand">${S.r.map(x=>`<span class="pc slot">${x}</span>`).join('')}</div><p>${esc(S.msg)}</p><div class="btns">${S.spin?'':slotBets().map(b=>`<button data-a="slot:${b}"${st.cash<b?' disabled':''}>Spin ${money(b)}</button>`).join('')+'<button class="ghost" data-a="slot:leave">Walk away</button>'}</div>`)}
function slotPay(r){if(r[0]==r[1]&&r[1]==r[2])return SLOTPAY[r[0]];return r.filter(x=>x=='\u{1F352}').length>=2?2:0}
function slotAct(p){if(!slot)return;if(p=='leave'){slot=null;return ovClose()}const b=+p;if(slot.spin||st.cash<b)return;st.cash-=b;slot.spin=1;slot.msg='Spinning...';const fin=[rollSym(),rollSym(),rollSym()];let n=0;
 const iv=setInterval(()=>{if(!slot){clearInterval(iv);return}n++;slot.r=slot.r.map((x,i)=>n>5+i*3?fin[i]:rollSym());beep(380+n*25,.02);
  if(n>=12){clearInterval(iv);slot.spin=0;const pay=slotPay(fin)*b;st.cash+=pay;slot.msg=pay?`${pay>=b*25?'JACKPOT! ':''}You win ${money(pay)}!`:'Nothing. The machine blinks smugly.';if(pay){beep(784,.1);beep(1047,.12,.1);if(pay>=b*25)beep(1568,.3,.22)}}
  if(!$('#ov').hidden)renderSlots()},90);renderSlots()}

/* ---------- Texas Hold'em ---------- */
let pk=null;
const HNAME=['high card','a pair','two pair','three of a kind','a straight','a flush','a full house','four of a kind','a straight flush'],rTxt=r=>r==14?'A':r==13?'K':r==12?'Q':r==11?'J':String(r);
function newDeck(){const d=[];for(const q of SUITS)for(let r=2;r<=14;r++)d.push({r,s:q});for(let i=d.length-1;i>0;i--){const j=Math.random()*(i+1)|0;[d[i],d[j]]=[d[j],d[i]]}return d}
function eval7(cards){const cnt={},su={};for(const c of cards){cnt[c.r]=(cnt[c.r]||0)+1;(su[c.s]=su[c.s]||[]).push(c.r)}
 const sHi=rs=>{const u=[...new Set(rs)].sort((a,b)=>b-a);if(u.includes(14))u.push(1);let run=1;for(let i=1;i<u.length;i++){if(u[i]==u[i-1]-1){if(++run>=5)return u[i]+4}else run=1}return 0};
 let fl=null;for(const k in su)if(su[k].length>=5)fl=su[k];if(fl){const h=sHi(fl);if(h)return[8,h]}
 const g=Object.entries(cnt).map(([r,n])=>[n,+r]).sort((a,b)=>b[0]-a[0]||b[1]-a[1]),rd=cards.map(c=>c.r).sort((a,b)=>b-a),not=(...x)=>rd.filter(r=>!x.includes(r));
 if(g[0][0]==4)return[7,g[0][1],not(g[0][1])[0]];
 if(g[0][0]==3&&g[1]&&g[1][0]>=2)return[6,g[0][1],g[1][1]];
 if(fl)return[5,...fl.sort((a,b)=>b-a).slice(0,5)];
 const h=sHi(rd);if(h)return[4,h];
 if(g[0][0]==3)return[3,g[0][1],...not(g[0][1]).slice(0,2)];
 if(g[0][0]==2&&g[1]&&g[1][0]==2)return[2,g[0][1],g[1][1],not(g[0][1],g[1][1])[0]];
 if(g[0][0]==2)return[1,g[0][1],...not(g[0][1]).slice(0,3)];
 return[0,...rd.slice(0,5)]}
const cmpH=(a,b)=>{for(let i=0;i<Math.max(a.length,b.length);i++){const d=(a[i]||0)-(b[i]||0);if(d)return d}return 0};
function pkStrength(n){const c=n.c,b=pk.board;if(!b.length){const[a,d]=[c[0].r,c[1].r].sort((x,y)=>y-x);return a==d?.5+(a-2)/24:(a+d-4)/48+(c[0].s==c[1].s?.06:0)+(a-d<=2?.04:0)}
 const e=eval7([...c,...b]);let v=[.15,.45,.62,.72,.8,.84,.9,.96,.99][e[0]];if(e[0]==1)v+=(e[1]-8)/40;if(e[0]==0)v+=(e[1]-10)/40;return Math.max(0,Math.min(1,v))}
const pkSize=()=>pk.B*(pk.street>=2?2:1),pkAct2=n=>pkStrength(n)+(Math.random()-.5)*.24,pkLive=()=>pk.npcs.filter(n=>n.in);
function openPoker(){if(!pk)pk={st:'stakes',log:['Three wiseguys look up from their cards. "Sit down, shopkeeper."']};renderPoker()}
function pkLog(m){pk.log.push(m);if(pk.log.length>5)pk.log.shift()}
function pkDeal(B){if(st.cash<B)return;const d=newDeck();st.cash-=B;Object.assign(pk,{B,deck:d,me:[d.pop(),d.pop()],board:[],pot:B*4,street:0,toCall:0,st:'act',log:[],
 npcs:[{n:'Sal "Two Cards"',sk:0},{n:'Big Tony',sk:3},{n:'Lucky Lou',sk:2}].map(o=>({...o,c:[d.pop(),d.pop()],in:true}))});pkLog(`Everyone antes ${money(B)}. You're first to act.`);beep(660,.05);renderPoker()}
function pkRespond(S,skip){for(const n of pkLive()){if(n===skip)continue;if(pkAct2(n)>.4){pk.pot+=S;pkLog(`${n.n} calls.`)}else{n.in=false;pkLog(`${n.n} folds.`)}}}
function pkNext(){if(!pkLive().length)return pkWin('Everyone folds to you.');pk.street++;pk.toCall=0;
 if(pk.street==1){pk.board.push(pk.deck.pop(),pk.deck.pop(),pk.deck.pop());pkLog('The flop.')}else if(pk.street<=3){pk.board.push(pk.deck.pop());pkLog(pk.street==2?'The turn.':'The river.')}else return pkShow();pk.st='act';renderPoker()}
function pkWin(why){st.cash+=pk.pot;pkLog(`${why} You win ${money(pk.pot)}!`);pk.st='done';pk.won=1;beep(784,.1);beep(1047,.15,.1);renderPoker()}
function pkShow(){const all=[{n:'You',c:pk.me,me:1},...pkLive()].map(o=>({...o,e:eval7([...o.c,...pk.board])}));let best=all[0];for(const o of all)if(cmpH(o.e,best.e)>0)best=o;const win=all.filter(o=>cmpH(o.e,best.e)==0),share=pk.pot/win.length;
 pk.st='done';pk.reveal=1;all.forEach(o=>{if(!o.me)pkLog(`${o.n} shows ${HNAME[o.e[0]]}.`)});
 if(win.some(o=>o.me)){st.cash+=share;pk.won=1;pkLog(`You win ${money(share)} with ${HNAME[best.e[0]]}!${win.length>1?' (split pot)':''}`);beep(784,.1);beep(1047,.15,.1)}else{pk.won=0;pkLog(`${best.n} takes the pot with ${HNAME[best.e[0]]}.`);beep(196,.25)}renderPoker()}
function pkAct(p){if(!pk)return;if(p=='leave'){pk=null;return ovClose()}
 if(p.startsWith('deal')){pk.reveal=0;pk.won=0;return pkDeal(+p.slice(4))}
 if(p=='fold'){pk.st='done';pk.won=0;pkLog('You fold. The wiseguys smirk.');return renderPoker()}
 const S=pkSize();
 if(p=='check'){const b=pkLive().find(n=>pkAct2(n)>.62);if(b){pk.pot+=S;pkLog(`${b.n} bets ${money(S)}.`);pkRespond(S,b);pk.toCall=S;pk.st='call';return renderPoker()}pkLog('Everyone checks.');return pkNext()}
 if(p=='bet'){if(st.cash<S)return;st.cash-=S;pk.pot+=S;pkLog(`You bet ${money(S)}.`);pkRespond(S);if(!pkLive().length)return pkWin('Everyone folds.');return pkNext()}
 if(p=='call'){if(st.cash<pk.toCall)return;st.cash-=pk.toCall;pk.pot+=pk.toCall;pkLog('You call.');return pkNext()}}
function renderPoker(){const P=pk,cd=(c,cls='')=>`<span class="pc ${cls}${c.s=='♥'||c.s=='♦'?' red':''}">${rTxt(c.r)}${c.s}</span>`,back='<span class="pc sm back"></span>';
 let h=`<h2>Texas Hold'em</h2><p class="note">Cash ${money(st.cash)}${P.pot?` · pot ${money(P.pot)}`:''}${P.B?` · bets ${money(P.B)} / ${money(P.B*2)}`:''}</p>`;
 if(P.st!='stakes'){h+=`<div class="pk-row">${P.npcs.map(n=>`<div class="who">${esc(n.n)}${n.in?'':' (folded)'}<div style="display:flex;gap:3px">${P.reveal&&n.in?n.c.map(c=>cd(c,'sm')).join(''):back+back}</div></div>`).join('')}</div>
  <p class="note">Board</p><div class="hand">${[0,1,2,3,4].map(i=>P.board[i]?cd(P.board[i]):'<span class="pc empty"></span>').join('')}</div>
  <p class="note">Your hand${P.board.length?` (${HNAME[eval7([...P.me,...P.board])[0]]})`:''}</p><div class="hand">${P.me.map(c=>cd(c)).join('')}</div>`}
 h+=`<p class="note">${P.log.map(esc).join('<br>')}</p><div class="btns">`;
 if(P.st=='stakes'||P.st=='done')h+=[10,50,200].map(v=>{const b=Math.round(v*K());return`<button data-a="pk:deal${b}"${st.cash<b*7?' disabled':''}>${P.st=='done'?'Next hand':'Sit down'}: ${money(b)} stakes</button>`}).join('')+'<button class="ghost" data-a="pk:leave">Leave the table</button>';
 else if(P.st=='act')h+=`<button class="on" data-a="pk:check">Check</button><button data-a="pk:bet"${st.cash<pkSize()?' disabled':''}>Bet ${money(pkSize())}</button><button class="ghost" data-a="pk:fold">Fold</button>`;
 else if(P.st=='call')h+=`<button class="on" data-a="pk:call"${st.cash<P.toCall?' disabled':''}>Call ${money(P.toCall)}</button><button class="ghost" data-a="pk:fold">Fold</button>`;
 ovOpen(h+'</div>')}
/* ---------- the park ---------- */
function parkBG(f,night){const x0=PX0,w=-4-PX0;R(x0,0,w,100,sky(f));if(night)for(let i=0;i<12;i++)R(x0+(i*53)%w,(i*17)%30+3,1,1,'#fff');
 for(let i=0;i<14;i++){const bh=18+((i*37)%26);R(x0+i*22,62-bh,20,bh+20,night?'#161c34':'#7a8aa8')}
 R(x0,72,w,28,'#3a7a3a');for(let i=0;i<60;i++)Rf(x0+(i*29)%w,74+(i*13)%24,T*2,1,'#4a9a4a');
 for(const [tx,s0] of [[-292,1],[-232,1.2],[-176,.9],[-120,1.15],[-60,1],[-20,.8]]){R(tx,66,3,32,'#3a2a20');cx.fillStyle=night?'#1e4a2a':'#2f6a3a';cx.beginPath();cx.ellipse(tx+1,56,15*s0,13*s0,0,0,7);cx.fill();cx.fillStyle=night?'#163a20':'#255a30';cx.beginPath();cx.ellipse(tx+5,61,10*s0,8*s0,0,0,7);cx.fill();cx.fillStyle='rgba(255,255,255,.12)';cx.beginPath();cx.ellipse(tx-4,50,6*s0,4*s0,0,0,7);cx.fill()}
 for(let i=0;i<10;i++){const fx=x0+8+i*29;R(fx,94,3,2,['#ff4f6a','#ffe24f','#ff4fd8','#ffffff'][i%4]);R(fx+1,96,1,2,'#2f6a3a')}
 R(x0,97,w,1,'#1a1a1a');for(let x=x0;x<-4;x+=5){R(x,94,1,6,'#1a1a1a');R(x,93,1,1,'#555')}
 R(-34,64,2,36,'#2a2a2a');R(-8,64,2,36,'#2a2a2a');R(-38,60,34,7,'#1a3a1a');R(-38,60,34,T,'#c8a040');cx.font='3px "Press Start 2P",monospace';cx.textAlign='center';cx.textBaseline='middle';cx.fillStyle='#ffd27a';cx.fillText('ROBOT PARK',-21,63.7)}
function chessTable(t,i){const x=t.x,y=110;Rf(x-8,y+8,16,1,'rgba(0,0,0,.3)');
 const seat=(sx,look,sit)=>{R(sx-2,y+5,5,1,'#5a4028');R(sx,y+6,1,3,'#3a2a1a');if(sit){cx.save();cx.beginPath();cx.rect(sx-10,0,20,y+5.5);cx.clip();person(sx,y+9,{kind:'robot',style:'',moving:false,...look});cx.restore()}};
 seat(x-9,t.a||{},!!t.a);seat(x+9,t.b,true);
 R(x-6,y,12,2,'#7a5a3a');R(x-1,y+2,2,6,'#5a4028');R(x-4,y+7,8,1,'#5a4028');
 for(let a=0;a<6;a++)Rf(x-5+a*1.67,y-T,1.67,T*2,a%2?'#e8dcc0':'#3a2a1a');
 const mv=((tP*.6+i)|0)%4;for(let k=0;k<4;k++)Rf(x-4.5+((k*3+mv*(k%2?1:-1)+20)%9),y-1,T*2,T,k<2?'#fff':'#111');
 if(t.bot&&!t.a&&(tP*.8+i)%3<.5)glyph('?',x-10,y-14,'#ffe24f')}
let ch=null;const PV={p:100,n:320,b:330,r:500,q:900,k:0},PGLY={k:'♚',q:'♛',r:'♜',b:'♝',n:'♞',p:'♟'};
const isW=c=>c&&c===c.toUpperCase(),own=(c,w)=>c&&(w?isW(c):!isW(c));
function chMoves(b,w,capsOnly){const mv=[],dirs={n:[[-2,-1],[-2,1],[-1,-2],[-1,2],[1,-2],[1,2],[2,-1],[2,1]],k:[[-1,-1],[-1,0],[-1,1],[0,-1],[0,1],[1,-1],[1,0],[1,1]],b:[[-1,-1],[-1,1],[1,-1],[1,1]],r:[[-1,0],[1,0],[0,-1],[0,1]]};dirs.q=[...dirs.b,...dirs.r];
 for(let i=0;i<64;i++){const c=b[i];if(!own(c,w))continue;const t=c.toLowerCase(),r=i>>3,f=i&7;
  if(t=='p'){const d=w?-1:1,r1=r+d;if(r1>=0&&r1<8){if(!capsOnly&&!b[r1*8+f]){mv.push([i,r1*8+f]);const r2=r+2*d;if((w?r==6:r==1)&&!b[r2*8+f])mv.push([i,r2*8+f])}for(const df of [-1,1]){const ff=f+df;if(ff<0||ff>7)continue;const j=r1*8+ff;if(capsOnly==='att'||(b[j]&&own(b[j],!w)))mv.push([i,j])}}continue}
  const slide=t=='b'||t=='r'||t=='q';for(const [dr,df] of dirs[t]){let rr=r+dr,ff=f+df;while(rr>=0&&rr<8&&ff>=0&&ff<8){const j=rr*8+ff;if(own(b[j],w))break;if(!capsOnly||b[j]||capsOnly==='att')mv.push([i,j]);if(b[j]||!slide)break;rr+=dr;ff+=df}}}
 return mv}
function chAttacked(b,sq,byW){return chMoves(b,byW,'att').some(m=>m[1]==sq)}
function chDo(b,m){const n=b.slice();let c=n[m[0]];n[m[0]]=null;if(c.toLowerCase()=='p'&&(m[1]<8||m[1]>55))c=isW(c)?'Q':'q';n[m[1]]=c;return n}
function chInCheck(b,w){const k=b.indexOf(w?'K':'k');return k<0||chAttacked(b,k,!w)}
function chLegal(b,w){return chMoves(b,w).filter(m=>!chInCheck(chDo(b,m),w))}
function chEval(b){let v=0;for(let i=0;i<64;i++){const c=b[i];if(!c)continue;const t=c.toLowerCase(),r=i>>3,f=i&7,cen=(3.5-Math.abs(3.5-f))+(3.5-Math.abs(3.5-r));let s0=PV[t]+(t=='n'||t=='b'?cen*4:t=='p'?(isW(c)?6-r:r-1)*6+cen:cen);v+=isW(c)?-s0:s0}return v}
function chSearch(b,d,a,be,w){const ms=chLegal(b,w);if(!ms.length)return chInCheck(b,w)?(w?100000:-100000):0;if(d==0)return chEval(b);
 ms.sort((m1,m2)=>(b[m2[1]]?PV[b[m2[1]].toLowerCase()]:0)-(b[m1[1]]?PV[b[m1[1]].toLowerCase()]:0));
 if(!w){let v=-1e9;for(const m of ms){v=Math.max(v,chSearch(chDo(b,m),d-1,a,be,true));a=Math.max(a,v);if(a>=be)break}return v}
 let v=1e9;for(const m of ms){v=Math.min(v,chSearch(chDo(b,m),d-1,a,be,false));be=Math.min(be,v);if(a>=be)break}return v}
function chBotMove(){const ms=chLegal(ch.b,false),d=ch.bot.d;let best=null,bv=-1e9;const sc=ms.map(m=>[m,chSearch(chDo(ch.b,m),d-1,-1e9,1e9,true)+(d==1?Math.random()*60:Math.random()*8)]);for(const [m,v] of sc)if(v>bv){bv=v;best=m}return best}
function openChess(i){const t=CHESS[i];if(!t.bot)return toast('"QUIET PLEASE. MOVE 4,812 IS CRITICAL."',1);if(ch&&ch.i==i&&ch.st!='done')return renderChess();
 ch={i,bot:t.bot,st:'stake',b:null,sel:-1,msg:`${t.bot.n} whirs and gestures at the empty stool. "CARE FOR A GAME, HUMAN?"`};renderChess()}
function chStart(stake){if(st.cash<stake)return;st.cash-=stake;const init='rnbqkbnrpppppppp'+' '.repeat(32)+'PPPPPPPPRNBQKBNR';Object.assign(ch,{b:[...init].map(c=>c==' '?null:c),st:'play',stake,sel:-1,ply:0,msg:'You play white. Your move.'});renderChess()}
function chEnd(r){ch.st='done';const s0=ch.stake;if(r=='win'){st.cash+=s0*2;st.rep=Math.min(100,st.rep+2);ch.msg=`CHECKMATE! You win ${money(s0)}. ${ch.bot.n}: "RECALCULATING... GOOD GAME."`;beep(784,.1);beep(1047,.15,.1)}
 else if(r=='draw'){st.cash+=s0;ch.msg='Draw. You get your stake back.'}else ch.msg=r=='resign'?`You resign. ${ch.bot.n} pockets ${money(s0)}.`:`Checkmate. ${ch.bot.n} pockets ${money(s0)}. "PREDICTABLE."`;if(r!='win'&&r!='draw')beep(196,.25);renderChess()}
function chAfterMove(){const wTurn=ch.ply%2==0,leg=chLegal(ch.b,wTurn);if(!leg.length)return chEnd(chInCheck(ch.b,wTurn)?(wTurn?'lose':'win'):'draw');if(ch.ply>=160)return chEnd('draw');return false}
function chessAct(p){if(!ch)return;if(p=='leave'){if(ch.st=='play'){toast('You can\'t walk away mid-game. Resign instead.',1);return}ch=null;return ovClose()}
 if(p.startsWith('stake'))return chStart(+p.slice(5));if(p=='resign'&&ch.st=='play')return chEnd('resign');
 if(p.startsWith('sq')&&ch.st=='play'&&ch.ply%2==0){const q=+p.slice(2),c=ch.b[q];
  if(ch.sel>=0){const m=chLegal(ch.b,true).find(m=>m[0]==ch.sel&&m[1]==q);if(m){ch.b=chDo(ch.b,m);ch.sel=-1;ch.ply++;beep(520,.04);if(chAfterMove()!==false)return;ch.msg=`${ch.bot.n} is thinking...`;renderChess();
    setTimeout(()=>{if(!ch||ch.st!='play')return;const bm=chBotMove();ch.b=chDo(ch.b,bm);ch.last=bm;ch.ply++;beep(340,.04);if(chAfterMove()!==false)return;ch.msg=chInCheck(ch.b,true)?'Check! Your move.':'Your move.';if(!$('#ov').hidden)renderChess()},ch.bot.d>=3?150:350);return}}
  ch.sel=own(c,true)?q:-1;renderChess()}}
function renderChess(){const C=ch;let h=`<h2>Chess · ${esc(C.bot.n)}</h2><p class="note">Cash ${money(st.cash)}${C.stake?` · stake ${money(C.stake)}, winner takes double`:''} · ${['','easy','medium','hard'][C.bot.d]}</p>`;
 if(C.b){const legal=C.sel>=0?chLegal(C.b,true).filter(m=>m[0]==C.sel).map(m=>m[1]):[];h+='<div class="chess">';for(let i=0;i<64;i++){const c=C.b[i],cl=((i>>3)+(i&7))%2?'d':'l';
  h+=`<button data-a="chess:sq${i}" class="${cl}${C.sel==i?' sel':''}${legal.includes(i)?' mv':''}${C.last&&(C.last[0]==i||C.last[1]==i)?' last':''}">${c?`<span class="${isW(c)?'cw':'cb'}">${PGLY[c.toLowerCase()]}</span>`:''}</button>`}h+='</div>'}
 h+=`<p>${esc(C.msg)}</p><div class="btns">`;
 if(C.st=='stake'||C.st=='done')h+=C.bot.stakes.map(v=>{const b=Math.round(v*K());return`<button data-a="chess:stake${b}"${st.cash<b?' disabled':''}>${C.st=='done'?'Rematch':'Play'} for ${money(b)}</button>`}).join('')+'<button class="ghost" data-a="chess:leave">Stand up</button>';
 else h+='<button class="ghost" data-a="chess:resign">Resign</button>';ovOpen(h+'</div>')}
let last=performance.now(),uiT=0;
function loop(t){const dt=Math.min(.05,(t-last)/1000);last=t;tP+=dt;
 if(cut){walk(dt);cut.t+=dt;cut.ch=Math.min(cutLine()[1].length,cut.ch+dt*40);cutUI();drawCut()}else{if(!paused&&!modal&&!arranging&&!st.over)sim(dt*speed);anim(dt*(paused?0:speed));if(walkOn&&!modal&&!arranging)updPlayer(dt);updRobber(dt);if(scene=='out'){updStreet(dt);drawStreet()}else if(scene=='casino')drawCasino();else if(scene=='hboat')drawHBInside();else draw();extraFX(dt)}hud();
 if((uiT+=dt)>1.5){uiT=0;checkGoals();const ae=document.activeElement;if(!ae||ae.tagName!='SELECT')renderTab()}
 requestAnimationFrame(loop)}
st=fresh();st.yr={sold:0,rev:0,genre:{},streak:0,bestStreak:0};renderTab();intro();requestAnimationFrame(loop);
}
