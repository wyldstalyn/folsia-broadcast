/* Pure presentation policy. A captured claim is never a live verification. */
(function(root){
 function evidence(p){
  if(!p.update)return 'NO ACTIVITY DATA';
  const v=p.verification;
  if(v.revision===p.update.revision && v.checked_at && v.state==='live')return 'OWNER VERIFIED · '+v.revision;
  if(v.revision===p.update.revision && v.checked_at && v.state==='not_live')return 'CHECKED · NOT LIVE';
  if(p.update.deployment_claim==='claimed')return 'SHIPPED CLAIM · UNVERIFIED';
  if(p.update.deployment_claim==='ready')return 'READY TO DEPLOY · NOT VERIFIED';
  return 'WORK '+p.update.work_status.replaceAll('_',' ').toUpperCase();
 }
 function freshness(p,now=Date.now()){
  if(!p.update)return 'No source data';
  const t=Date.parse(p.update.source.occurred_at);
  if(!Number.isFinite(t))return 'Source time unknown';
  const age=Math.max(0,Math.floor((now-t)/60000));
  return (age>120?'Stale · ':'Source · ')+(age<60?age+'m ago':age<1440?Math.floor(age/60)+'h ago':Math.floor(age/1440)+'d ago');
 }
 root.FolsiaModel={evidence,freshness};
})(globalThis);
