import { supabase } from "./supabase/client.js";
const $ = s => document.querySelector(s);
const esc = s => String(s ?? "").replace(/[&<>"']/g, c => ({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
const money = n => new Intl.NumberFormat("en-NG",{style:"currency",currency:"NGN",maximumFractionDigits:0}).format((n||0)/100);
let products=[], cart=JSON.parse(localStorage.getItem("ozi-cart-v2")||"[]"), active="All", search="";
const root=document.createElement("div"); root.id="showroomApp"; root.hidden=true; document.querySelector("main").after(root);
function sync(){localStorage.setItem("ozi-cart-v2",JSON.stringify(cart));window.oziCart=cart;document.dispatchEvent(new CustomEvent("ozi:cart-updated",{detail:cart}));const n=$("#cartCount");if(n)n.textContent=cart.reduce((a,x)=>a+x.qty,0)}
const href=p=>"#product/"+encodeURIComponent(p.slug||p.id);
document.querySelectorAll("[data-shop-category]").forEach(a=>a.addEventListener("click",e=>{
  e.preventDefault();
  active=a.dataset.shopCategory;
  location.hash="showroom";
  showroom();
}));
const headerSearch=$("#searchInput");
if(headerSearch) headerSearch.addEventListener("input",e=>{
  search=e.target.value;
  location.hash="showroom";
  showroom();
});
$("#searchClose")?.addEventListener("click",()=>{
  search="";
  if(headerSearch) headerSearch.value="";
  showroom();
});

async function load(){const q=await supabase.from("products").select("id,name,slug,description,price_kobo,fulfilment,requires_quote,dimensions,materials,category:categories(name),product_images(image_url,alt_text,is_primary,sort_order)").eq("is_active",true).order("is_featured",{ascending:false});if(!q.error)products=q.data||[]}
function route(){const h=location.hash.slice(1);if(h==="cart"||h.startsWith("product/")){root.hidden=false;document.querySelector("main").hidden=true;if(h==="cart")cartPage();else productPage(decodeURIComponent(h.slice(8)))}else if(h==="showroom"){document.querySelector("main").hidden=true;root.hidden=false;showroom()}else{root.hidden=true;document.querySelector("main").hidden=false}}
function showroom(){
const cats=["All","Living","Dining","Bedroom","Storage","Office","Kitchen","Decor"];
const list=products.filter(p=>(active==="All"||(active==="Decor"?(p.category?.name||"").toLowerCase().includes("décor"):(p.category?.name||"").toLowerCase().includes(active==="Living"?"living room":active==="Storage"?"wardrobes":active.toLowerCase())))&&(p.name+" "+(p.category?.name||"")+" "+(p.description||"")).toLowerCase().includes(search.toLowerCase()));
root.innerHTML='<section class="page-shell showroom-page"><p class="eyebrow">THE OZI SHOWROOM</p><h1>Find the piece<br><em>that feels like home.</em></h1><input id="showSearch" class="showroom-search" placeholder="Search wardrobes, couch sets, bedframes..." value="'+esc(search)+'"><nav class="showroom-cats">'+cats.map(c=>'<button data-cat="'+c+'" class="'+(active===c?"active":"")+'">'+(c==="Living"?"Sitting room":c==="Decor"?"Decorations":c==="All"?"All furniture":c)+'</button>').join("")+'</nav><div class="showroom-grid">'+list.map(p=>'<a class="showroom-card" href="'+href(p)+'"><img src="'+esc(p.product_images?.find(i=>i.is_primary)?.image_url||p.product_images?.[0]?.image_url||("https://placehold.co/700x600/f0ece4/59645a?text="+encodeURIComponent(p.name)))+'" alt="'+esc(p.name)+'"><div><span>Design option · confirm availability</span><h3>'+esc(p.name)+'</h3><p>'+esc(p.category?.name||"Furniture")+'</p><strong>'+(p.requires_quote||!p.price_kobo?"Ask for a quote":money(p.price_kobo))+'</strong></div></a>').join("")+'</div></section>';
$("#showSearch").oninput=e=>{search=e.target.value;showroom();const i=$("#showSearch");i.focus();i.setSelectionRange(search.length,search.length)};
root.querySelectorAll("[data-cat]").forEach(b=>b.onclick=()=>{active=b.dataset.cat;showroom()});

}
function makeDisplayVariants(p){
 const n=(p.name||"").toLowerCase(),cat=(p.category?.name||"").toLowerCase();
 const wood=[["Natural oak","Wood grain","Matte"],["Warm walnut","Wood grain","Satin"],["Mahogany","Wood grain","Satin"],["Wenge","Dark wood grain","Matte"],["Ash grey","Plain laminate","Matte"],["Ivory cream","Plain laminate","Smooth"],["Matte black","Plain laminate","Matte"],["Teak","Wood grain","Satin"],["Stone grey","Textured laminate","Matte"],["High-gloss white","Plain laminate","High gloss"]];
 const fabric=[["Velvet","Forest green","Plain"],["Velvet","Navy blue","Plain"],["Chenille","Warm beige","Textured"],["Chenille","Charcoal","Textured"],["Linen-look","Oatmeal","Woven"],["Linen-look","Stone grey","Woven"],["Leatherette","Cognac","Smooth"],["Leatherette","Black","Smooth"],["Woven fabric","Terracotta","Patterned"],["Woven fabric","Cream","Patterned"],["Boucle","Ivory","Loop texture"],["Woven fabric","Olive","Plain"]];
 const dining=[["Rectangular","Natural oak","4 chairs"],["Rectangular","Warm walnut","6 chairs"],["Rectangular","Matte black","8 chairs"],["Round","Natural oak","4 chairs"],["Round","Warm walnut","6 chairs"],["Oval","Stone grey","6 chairs"],["Oval","Mahogany","8 chairs"],["Square","Ivory cream","4 chairs"],["Square","Walnut","6 chairs"],["Extendable rectangular","Natural oak","6 to 8 chairs"],["Extendable rectangular","Walnut","8 to 10 chairs"],["Round","High-gloss white","4 chairs"]];
 let rows;
 if(/sofa|couch|loveseat|armchair|accent chair|recliner/.test(n)) rows=fabric.map(([material,colour,pattern])=>({name:material+" · "+colour+" · "+pattern,options:{material,colour,pattern,configuration:/four-piece|complete.*set|coordinated/.test(n)?"1 three-seater + 1 two-seater + 2 single-seaters":/three-seater/.test(n)?"Three-seater":/two-seater/.test(n)?"Two-seater":"Confirm seating configuration"}}));
 else if(cat==="dining"||/dining/.test(n)) rows=dining.map(([shape,finish,seating])=>({name:shape+" · "+finish+" · "+seating,options:{table_shape:shape,table_finish:finish,seating,chair_style:/chair/.test(n)?"Upholstered dining chair":"Matching dining chairs"}}));
 else if(/wardrobe|cabinet|kitchen|plywood|hdf|mdf|shelf|shelving|tv console|media unit|centre table|center table|office table|desk|wall panel|storage/.test(n+" "+cat)) rows=wood.map(([board_colour,board_design,finish])=>({name:board_colour+" · "+board_design+" · "+finish,options:{board_colour,board_design,finish,material:"Confirm HDF / MDF / plywood specification"}}));
 else return null;
 return rows.map((r,i)=>({id:"display-"+i,name:r.name,options:r.options,price_adjustment_kobo:0,is_display_option:true}));
}
\nasync function productPage(key){
let p=products.find(x=>String(x.id)===key||x.slug===key);
if(!p){root.innerHTML='<section class="page-shell">Loading product details…</section>';let q=await supabase.from("products").select("id,name,slug,description,price_kobo,fulfilment,requires_quote,dimensions,materials,category:categories(name),product_images(image_url,alt_text,is_primary,sort_order)").eq("slug",key).maybeSingle();if(!q.data)q=await supabase.from("products").select("id,name,slug,description,price_kobo,fulfilment,requires_quote,dimensions,materials,category:categories(name),product_images(image_url,alt_text,is_primary,sort_order)").eq("id",key).maybeSingle();p=q.data}
if(!p){root.innerHTML='<section class="page-shell"><h1>Product not found</h1><a href="#collection">Back to showroom</a></section>';return}
const q=await supabase.from("product_variants").select("id,name,options,price_adjustment_kobo").eq("product_id",p.id).eq("is_active",true);let variants=q.data||[];if(p.requires_quote)variants=makeDisplayVariants(p)||variants;const images=(p.product_images||[]).sort((a,b)=>a.sort_order-b.sort_order),image=images.find(i=>i.is_primary)?.image_url||images[0]?.image_url||("https://placehold.co/900x800/f0ece4/59645a?text="+encodeURIComponent(p.name));
root.innerHTML='<section class="page-shell detail-page"><a class="back-link" href="#collection">← Back to showroom</a><div class="detail-layout"><div><img id="detailHero" class="detail-hero" src="'+esc(image)+'" alt="'+esc(p.name)+'"><div class="detail-thumbs">'+images.map(i=>'<button data-image="'+esc(i.image_url)+'"><img src="'+esc(i.image_url)+'" alt="Product view"></button>').join("")+'</div></div><div class="detail-info"><p class="eyebrow">'+esc(p.category?.name||"Ozi showroom")+'</p><h1>'+esc(p.name)+'</h1><p>'+esc(p.description||"Furniture made to complement your space.")+'</p><h2 id="detailPrice">'+(p.requires_quote||!p.price_kobo?"Price on request":money(p.price_kobo))+'</h2><label>Choose colour, design, material or size<select id="variant"><option value="">Select configured option</option>'+variants.map(v=>'<option value="'+v.id+'">'+esc(v.name)+' · '+esc(Object.entries(v.options||{}).filter(([k,val])=>typeof val==='string'&&val.length<80).map(([k,val])=>val).join(' · '))+'</option>').join("")+'</select></label><p id="variantPreview" class="variant-preview">Choose a colour or finish to preview it on this product.</p><p>'+(variants.length?"Select an option to see its configured price.":"This is a design enquiry. Contact us to confirm colours, finishes, materials, sizes and price.")+'</p><div class="quantity-control"><span>Quantity</span><button id="qtyMinus">−</button><output id="qty">1</output><button id="qtyPlus">+</button></div><button id="addSelected" class="button button-dark" '+(variants.length?"disabled":"")+'>'+(variants.length?"Choose an option first":"Options by enquiry")+'</button><a class="text-link" target="_blank" rel="noopener" href="https://wa.me/2349155509005?text='+encodeURIComponent("Hello Ozi Furniture, I am interested in "+p.name+". Please share options and prices.")+'">Ask about this design on WhatsApp →</a><div class="detail-facts"><p><b>Materials</b><span>'+esc((p.materials||[]).join(", ")||"Confirm with store")+'</span></p><p><b>Dimensions</b><span>'+esc(JSON.stringify(p.dimensions||{})==="{}"?"Made to suit your space":JSON.stringify(p.dimensions))+'</span></p><p><b>Availability</b><span>'+(p.fulfilment==="made_to_order"?"Made to order":"Confirm with store")+'</span></p></div></div></div></section>';
let qty=1;$("#qtyMinus").onclick=()=>{$("#qty").textContent=String(qty=Math.max(1,qty-1))};$("#qtyPlus").onclick=()=>{$("#qty").textContent=String(qty=Math.min(50,qty+1))};
$("#variant").onchange=e=>{
const v=variants.find(x=>x.id===e.target.value),hero=$("#detailHero"),preview=$("#variantPreview");
$("#detailPrice").textContent=v&&!p.requires_quote?money(p.price_kobo+v.price_adjustment_kobo):"Price on request";
$("#addSelected").disabled=!v;
$("#addSelected").textContent=v?(p.requires_quote?"Add design to quote cart →":"Add selected option to cart →"):"Choose an option first";
if(!v){hero.style.filter="none";if(preview)preview.textContent="Choose a colour or finish to preview it on this product.";return}
const opts=v.options||{}, exactImage=opts.image_url||opts.preview_image_url||"";
if(exactImage){hero.src=exactImage;hero.style.filter="none"}
else{
 const key=String(opts.preview_tint||opts.colour||opts.color||opts.finish||"").toLowerCase();
 const filters=[
  [/walnut|mahogany|cherry|dark wood/,"sepia(.48) saturate(1.25) brightness(.78)"],
  [/oak|wood|natural|beech|teak/,"sepia(.34) saturate(1.12) brightness(.96)"],
  [/white|ivory|cream/,"grayscale(.12) brightness(1.18)"],
  [/black|charcoal|graphite/,"grayscale(.65) brightness(.62)"],
  [/grey|gray|silver/,"grayscale(.75) brightness(.92)"],
  [/blue|navy/,"sepia(.15) hue-rotate(165deg) saturate(1.25)"],
  [/green|olive/,"sepia(.2) hue-rotate(55deg) saturate(1.25)"],
  [/beige|sand|tan/,"sepia(.32) saturate(.82) brightness(1.04)"]
 ];
 hero.style.filter=(filters.find(([re])=>re.test(key))||[])[1]||"none";
}
if(preview)preview.textContent="Preview: "+Object.entries(opts).filter(([k,val])=>!["image_url","preview_image_url","preview_tint"].includes(k)&&typeof val!=="object").map(([k,val])=>k.replace(/_/g," ")+": "+val).join(" · ")+(exactImage?" · exact variant image":" · visual colour preview");
};
$("#addSelected").onclick=()=>{const v=variants.find(x=>x.id===$("#variant").value);if(!v){window.open("https://wa.me/2349155509005?text="+encodeURIComponent("Hello Ozi Furniture, please help me choose options and get a quote for "+p.name+"."),"_blank","noopener");return}const old=cart.find(x=>x.id===p.id&&x.variantId===v.id);if(old)old.qty+=qty;else cart.push({id:p.id,variantId:v.id,variantName:v.name,options:v.options||{},price_kobo:p.price_kobo,price_adjustment_kobo:v.price_adjustment_kobo||0,requires_quote:p.requires_quote,qty,db:true});sync();location.hash="cart"};
root.querySelectorAll("[data-image]").forEach(b=>b.onclick=()=>{$("#detailHero").src=b.dataset.image});
}

const renderProductPageBase=productPage;
productPage=async function(routeKey){
  const [slug,queryString=""]=routeKey.split("?");
  const editIndex=new URLSearchParams(queryString).get("edit");
  await renderProductPageBase(slug);
  if(editIndex===null)return;
  const idx=Number(editIndex), old=cart[idx], select=$("#variant");
  if(!old||!select)return;
  select.value=old.variantId||"";
  select.dispatchEvent(new Event("change"));
  let qty=old.qty||1;
  $("#qty").textContent=String(qty);
  $("#qtyMinus").onclick=()=>{$("#qty").textContent=String(qty=Math.max(1,qty-1))};
  $("#qtyPlus").onclick=()=>{$("#qty").textContent=String(qty=Math.min(50,qty+1))};
  $("#addSelected").onclick=async()=>{
    const variantId=select.value;
    if(!variantId)return;
    const p=products.find(x=>String(x.id)===String(old.id));
    if(variantId.startsWith("display-")){
      const v=makeDisplayVariants(p)?.find(x=>x.id===variantId);if(!v)return;
      cart[idx]={id:p.id,variantId:v.id,variantName:v.name,options:v.options||{},price_kobo:p.price_kobo,price_adjustment_kobo:0,requires_quote:true,qty,db:false};
    }else{
      const {data:v,error}=await supabase.from("product_variants").select("id,name,options,price_adjustment_kobo").eq("id",variantId).single();
      if(error||!v)return;
      cart[idx]={id:p.id,variantId:v.id,variantName:v.name,options:v.options||{},price_kobo:p.price_kobo,price_adjustment_kobo:v.price_adjustment_kobo||0,requires_quote:p.requires_quote,qty,db:true};
    }
    sync();
    location.hash="cart";
  };
};
function cartPage(){
root.innerHTML='<section class="page-shell cart-page"><a class="back-link" href="#collection">← Continue shopping</a><div class="section-heading"><h1>Your cart.</h1><button id="clearShowCart" class="commerce-switch">Clear cart</button></div><div class="cart-page-layout"><div id="cartRows"></div><aside class="cart-summary"><p class="eyebrow">ORDER SUMMARY</p><div class="commerce-row"><span>Subtotal</span><strong id="cartSubtotal">Price confirmation required</strong></div><p>Delivery fee will be confirmed for your address at checkout.</p><button id="showCheckout" class="button button-dark">Proceed to checkout →</button></aside></div></section>';
const host=$("#cartRows");host.innerHTML=cart.length?cart.map((x,i)=>{const p=products.find(y=>y.id===x.id);return p?'<article class="showroom-cart-item"><img src="'+esc(p.product_images?.[0]?.image_url||"https://placehold.co/180")+'" alt="'+esc(p.name)+'"><div><a href="'+href(p)+'"><h3>'+esc(p.name)+'</h3></a><p>Variant selected: '+esc(x.variantName||"To be confirmed")+'</p><div class="quantity-control"><button data-dec="'+i+'">−</button><output>'+x.qty+'</output><button data-inc="'+i+'">+</button></div><a class="commerce-switch" href="'+href(p)+'?edit='+i+'">Change options</a><button class="remove-item" data-remove="'+i+'">Remove</button></div></article>':""}).join(""):'<p>Your cart is empty. Explore the showroom to find your next favourite piece.</p>';
let total=0;cart.forEach(x=>{const p=products.find(y=>y.id===x.id);if(p?.price_kobo&&!x.requires_quote)total+=(p.price_kobo+(x.price_adjustment_kobo||0))*x.qty});const quoteOnly=cart.some(x=>x.requires_quote);$("#cartSubtotal").textContent=quoteOnly?"Quote required":total?money(total):"Price confirmation required";
root.querySelectorAll("[data-dec]").forEach(b=>b.onclick=()=>{const x=cart[+b.dataset.dec];x.qty=Math.max(1,x.qty-1);sync();cartPage()});
root.querySelectorAll("[data-inc]").forEach(b=>b.onclick=()=>{cart[+b.dataset.inc].qty=Math.min(50,cart[+b.dataset.inc].qty+1);sync();cartPage()});
root.querySelectorAll("[data-remove]").forEach(b=>b.onclick=()=>{cart.splice(+b.dataset.remove,1);sync();cartPage()});
$("#clearShowCart").onclick=()=>{if(confirm("Clear all items from your cart?")){cart=[];sync();cartPage()}};
$("#showCheckout").textContent=quoteOnly?"Request quote on WhatsApp →":"Proceed to checkout →";$("#showCheckout").onclick=()=>{if(quoteOnly){const lines=cart.map(x=>{const p=products.find(y=>y.id===x.id);return (p?.name||"Furniture")+" | "+(x.variantName||"Options to confirm")+" | Quantity: "+x.qty}).join("\n");window.open("https://wa.me/2349155509005?text="+encodeURIComponent("Hello Ozi Furniture, please prepare a quotation for these showroom selections:\n"+lines),"_blank","noopener");return}window.oziCart=cart;if(cart.length)window.oziCheckout?.()};
}
window.oziCart=cart;window.oziCart=cart;window.oziCart=cart;window.addEventListener("hashchange",route);
document.addEventListener("ozi:cart-updated",e=>{cart=e.detail||[]});
load().then(()=>{sync();if(location.hash==="#cart"||location.hash==="#showroom"||location.hash.startsWith("#product/"))route()});
