import {readFileSync,writeFileSync} from 'node:fs';
const jejak=JSON.parse(readFileSync('docs/jejak.json','utf8'));
const aset=Object.fromEntries(['logo','singa','motor','sate'].map(n=>[n,'data:image/png;base64,'+readFileSync('assets/'+n+'.png').toString('base64')]));
writeFileSync('docs/simulasi.html',`<!doctype html><html lang="id"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Ngojek • Jejak pesanan</title><style>
*{box-sizing:border-box}body{margin:0;background:#f0f4fc;color:#102441;font:16px "Segoe UI",sans-serif}main{max-width:1060px;margin:auto;padding:32px}header,nav,.bar,.judul{display:flex;align-items:center;gap:12px}header{font-size:25px;font-weight:800;letter-spacing:-1px}header img{width:48px;border-radius:14px}small{font-size:13px;letter-spacing:0;font-weight:500;color:#506283}header small{margin-left:auto}nav{margin:26px 0 20px}button{font:600 15px inherit;font-family:inherit;font-size:15px;font-weight:600;border:0;background:white;color:#25405b;border-radius:16px;padding:14px 20px;cursor:pointer}button[aria-pressed=true],#putar{background:#1646ed;color:white}section{padding:25px 28px;border-radius:26px;background:#10264d;color:white;display:flex;align-items:center;justify-content:space-between}section small{color:#bccdfb}h1{margin:8px 0;font-size:28px;letter-spacing:-.8px}#angka{font-size:24px;font-weight:600}#peran{display:grid;grid-template-columns:repeat(3,1fr);gap:14px;margin:18px 0}article{background:white;border-radius:24px;padding:20px;min-height:245px}.judul img{width:66px}b{display:block;font-size:21px}h3{margin:22px 0 6px;color:#1543db;font-size:19px}p{font-size:15px;line-height:1.6;margin:6px 0;color:#425578}.bar{padding:4px 0 14px}input{flex:1;min-width:65px;accent-color:#1646ed}#asal{font-size:14px;color:#c3d8ff}footer{color:#516489;font-size:13px;line-height:1.5}button:disabled{opacity:.5;cursor:default} @media(max-width:690px){main{padding:16px}#peran{grid-template-columns:1fr}article{min-height:0;padding:14px}.judul img{width:44px}h3{margin:8px 0}h1{font-size:20px}section{padding:18px}button{padding:10px}.bar{gap:5px}header small{max-width:130px}}</style>
<main><header><img alt="" src="${aset.logo}">Ngojek<small>Rekaman uji WebSocket • v0.2.0</small></header>
<nav><button id="ride">01 &nbsp; Motor</button><button id="food">02 &nbsp; Kuliner</button></nav>
<section><div><small id="total"></small><h1 id="aksi"></h1><div id="asal">Gedung Sate → Stasiun Bandung</div></div><span id="angka"></span></section>
<div id="peran" aria-live="polite"></div>
<div class="bar"><button id="prev" aria-label="Sebelumnya">←</button><button id="putar">Putar</button><input aria-label="Langkah" id="slider" type="range" min="0"><button id="next" aria-label="Berikutnya">→</button></div>
<footer>Data dari dua transaksi pengujian lokal. Setiap kolom mengikuti data yang diterima akun tersebut. Tampilan ini memutar ulang hasil uji tanpa mengirim pesanan baru.</footer></main>
<script>
const data=${JSON.stringify(jejak).replaceAll('<','\\u003c')},gambar=${JSON.stringify(aset)};
const el=id=>document.getElementById(id);
let i=0,timer=null;
function tampil(n){
 i=Math.min(Math.max(n,0),data.length-1);
 const d=data[i],p=d.Pelanggan,baris=data.filter(x=>x.Pelanggan.id===p.id);
 el('ride').setAttribute('aria-pressed',p.id===1);el('food').setAttribute('aria-pressed',p.id===2);
 el('aksi').textContent=d.aksi;el('angka').textContent=(baris.indexOf(d)+1)+'/'+baris.length;
 el('total').textContent='PESANAN #'+p.id+'   •   '+p.layanan+'   •   Rp'+p.total.toLocaleString('id-ID');
 el('slider').value=i;el('prev').disabled=i===0;el('next').disabled=i===data.length-1;
 el('peran').replaceChildren();
 for(const [jenis,nama,foto] of [['Pelanggan','Dina','singa'],['Pengemudi','Raka','motor'],['Mitra','Dapur Dago','sate']]){
 const a=d[jenis],k=document.createElement('article');
 k.innerHTML='<div class="judul"><img alt="" src="'+gambar[foto]+'"><div><small>'+jenis+'</small><b>'+nama+'</b></div></div><h3></h3><p></p><p></p>';
 const s=a?(a.diterima?'Dikonfirmasi pelanggan':a.status===2&&a.tiba?'Pengemudi sudah tiba':a.status===0&&a.disiapkan?'Sedang disiapkan':['Menunggu dapur',jenis==='Pengemudi'?'Tawaran masuk':'Mencari pengemudi','Menuju jemput','Dalam perjalanan','Selesai'][a.status]):jenis==='Mitra'?'Tidak terlibat':'Belum ada tawaran';
 k.querySelector('h3').textContent=s;
 k.querySelector('p').textContent=a?(a.pengemudi?'Pengemudi • '+a.pengemudi:'Pesanan #'+a.id+' • '+a.layanan):'Pesanan tidak dikirim ke akun ini.';
 k.lastChild.textContent=a?(jenis==='Mitra'?'Isi chat tidak dibagikan':a.chat+' pesan dalam chat'):'';
 el('peran').append(k);
 }}
function stop(){clearInterval(timer);timer=null;el('putar').textContent='Putar'}
function lompat(n){stop();tampil(n)}
el('slider').max=data.length-1;el('slider').oninput=e=>lompat(+e.target.value);
el('prev').onclick=()=>lompat(i-1);el('next').onclick=()=>lompat(i+1);
el('food').onclick=()=>lompat(data.findIndex(x=>x.Pelanggan.id===2));el('ride').onclick=()=>lompat(0);
el('putar').onclick=()=>{if(timer)return stop();if(i===data.length-1)tampil(0);el('putar').textContent='Jeda';timer=setInterval(()=>{tampil(i+1);if(i===data.length-1)stop()},2100)};
tampil(0)
</script></html>`);

