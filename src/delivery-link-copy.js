// Plan a manual copy without making network requests or changing the source.
// Only matching, nonempty group links are copied; other target fields survive.
function validUrl(value){
 if(typeof value!=='string'||value.length>2048||/\s/.test(value))return false;
 try{const u=new URL(value);return u.protocol==='https:'&&!u.username&&!u.password&&!!u.hostname}catch{return false}
}
export function planDeliveryLinkCopy(source,visibleTeamIds){
 if(!source||!Array.isArray(visibleTeamIds))throw new Error('Escolha uma atividade anterior.');
 if(source.delivery_destination_mode==='group'){
  const links=source.delivery_group_links;
  if(!links||typeof links!=='object'||Array.isArray(links))throw new Error('Esta atividade não tem links por grupo disponíveis.');
  const result={};
  for(const id of visibleTeamIds){const value=links[id];if(typeof value==='string'&&value.trim()!==''){if(!validUrl(value))throw new Error('A atividade anterior contém um link inválido.');result[id]=value}}
  if(!Object.keys(result).length)throw new Error('A atividade anterior não tem links para estes grupos.');
  return {mode:'group',links:result};
 }
 if(source.delivery_destination_mode!==undefined&&source.delivery_destination_mode!=='all')throw new Error('Tipo de link desconhecido.');
 if(!validUrl(source.delivery_destination_url))throw new Error('A atividade anterior não tem um link para toda a turma.');
 return {mode:'all',url:source.delivery_destination_url};
}
