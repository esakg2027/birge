const fs=require('fs');const path=require('path');
const bundle=fs.readFileSync(path.join(__dirname,'supabase.mjs'),'utf8');
exports.state={requests:[],mock:null};
exports.newPage=async function(browser,opts){
  const ctx=await browser.newContext(opts||{});
  await ctx.route('**/*',async route=>{
    const u=route.request().url();
    if(u.startsWith('http://localhost')||u.startsWith('data:')||u.startsWith('blob:'))return route.continue();
    if(u.includes('esm.sh/@supabase/supabase-js'))return route.fulfill({status:200,contentType:'application/javascript',headers:{'access-control-allow-origin':'*'},body:bundle});
    if(u.includes('.supabase.co')){
      exports.state.requests.push(route.request().method()+' '+u.replace(/^https:\/\/[^/]+/,''));
      if(exports.state.mock){const r=exports.state.mock(route.request());if(r)return route.fulfill({headers:{'access-control-allow-origin':'*','access-control-allow-headers':'*'},...r})}
      if(route.request().method()==='OPTIONS')return route.fulfill({status:204,headers:{'access-control-allow-origin':'*','access-control-allow-headers':'*','access-control-allow-methods':'*'}});
      return route.fulfill({status:200,contentType:'application/json',headers:{'access-control-allow-origin':'*'},body:'[]'});
    }
    return route.abort();
  });
  return ctx.newPage();
};
