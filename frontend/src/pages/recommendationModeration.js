import {workspaceUi,dateText} from './coopWorkspaceUi.js';
import {showConfirmModal,showToast} from '../ui/feedback.js';
const labels={private:'ส่วนตัว',pending_review:'รอตรวจข้อความ',approved:'อนุมัติการเผยแพร่',rejected:'ไม่อนุมัติการเผยแพร่'};
export function mountRecommendationModeration({root,request,dialog,live,onError}) {
  const {node,button,field,table,pager,grid}=workspaceUi(root.ownerDocument),form=node('form',undefined,'coop-workspace-filters'),message=node('p'),list=node('div'),pages=node('div');
  const q=field(form,'q','ค้นหาบริษัท / เหตุผล'),status=field(form,'status','สถานะ',[['pending_review','รอตรวจข้อความ'],['approved','อนุมัติ'],['rejected','ไม่อนุมัติ'],['all','ทุกสถานะที่ยินยอมเผยแพร่']]);
  const search=node('button','ค้นหา','teacher-button');search.type='submit';form.append(search);message.setAttribute('role','status');
  root.append(node('h2','ความคิดเห็นนักศึกษา'),node('p','ตรวจข้อความด้านความเป็นส่วนตัว ความปลอดภัย และการเผยแพร่ ไม่เปลี่ยนความคิดเห็นหรือเหตุผลแทนนักศึกษา และไม่ปฏิเสธเพียงเพราะเป็นความคิดเห็นเชิงลบ','coop-workspace-note'),form,message,list,pages);
  let serial=0,detailSerial=0,disposed=false,busy=false,page=1,confirmation=null;
  const alive=()=>!disposed&&live()&&root.isConnected;
  async function load(next=page){if(!alive()||busy)return;busy=true;const ticket=++serial;message.textContent='กำลังโหลดความคิดเห็น...';list.replaceChildren();pages.replaceChildren();for(const c of form.elements)c.disabled=true;
    try{const result=await request(`/recommendations?${new URLSearchParams({q:q.value.trim(),status:status.value,page:next})}`);if(!alive()||ticket!==serial)return;page=result.pagination.page;
      if(!result.items.length)list.append(node('p','ไม่มีความคิดเห็นในสถานะที่เลือก'));
      else table(list,['บริษัท','ความคิดเห็น','สถานะ','แก้ไขล่าสุด','รายละเอียด'],result.items.map(item=>{const detail=button('ตรวจข้อความ / ดูประวัติ',()=>open(item.id,detail));return [item.company_name,({recommended:'แนะนำ',not_recommended:'ไม่แนะนำ',unsure:'ไม่แน่ใจ'})[item.recommendation],labels[item.moderation_status],dateText(item.updated_at),detail];}),'ความคิดเห็นที่นักศึกษายินยอมส่งตรวจ');
      pager(pages,result,next=>load(next));message.textContent='แสดงเฉพาะความคิดเห็นที่นักศึกษายินยอมเผยแพร่';
    }catch(error){if(alive()&&ticket===serial){message.textContent=error.message||'โหลดข้อมูลไม่ได้';list.append(button('ลองโหลดอีกครั้ง',()=>load()));onError(error);}}
    finally{if(ticket===serial){busy=false;for(const c of form.elements)c.disabled=false;}}
  }
  async function open(id,opener){dialog.open('ตรวจความคิดเห็นขอเผยแพร่',opener,()=>++detailSerial);const ticket=++detailSerial;dialog.message.textContent='กำลังโหลด...';
    try{const {item,reviews}=await request(`/recommendations/${id}`);if(!alive()||ticket!==detailSerial||!dialog.isOpen)return;
      dialog.message.textContent='';grid(dialog.body,[['บริษัท',item.company_name],['ความคิดเห็น',({recommended:'แนะนำ',not_recommended:'ไม่แนะนำ',unsure:'ไม่แน่ใจ'})[item.recommendation]],['เหตุผล',item.reason],['สถานะ',labels[item.moderation_status]],['ฉบับที่',item.version]]);
      if(!item.identity_valid)dialog.body.append(node('p','Company ID ของรอบฝึกงานเปลี่ยน ไม่สามารถอนุมัติการเผยแพร่','coop-workspace-note'));
      dialog.body.append(node('h3','ประวัติการตรวจข้อความ'));
      for(const review of reviews)dialog.body.append(node('p',`ฉบับ ${review.revision} · ${review.actor_role==='super_admin'?'ผู้ดูแลระบบ':'เจ้าหน้าที่'} · ${review.decision==='approve'?'อนุมัติ':'ไม่อนุมัติ'} · ${dateText(review.created_at)}${review.reason?` · ${review.reason}`:''}`));
      if(!reviews.length)dialog.body.append(node('p','ยังไม่มีประวัติการตรวจข้อความ'));
      dialog.footer.append(button('ปิด',()=>dialog.close()));
      if(item.moderation_status==='pending_review'&&item.identity_valid)for(const [decision,label] of [['reject','ไม่อนุมัติการเผยแพร่'],['approve','อนุมัติการเผยแพร่']]){
        const action=button(label,()=>{if(confirmation||dialog.busy)return;let changed=false;
          confirmation=showConfirmModal({title:label,message:`${label}ฉบับ ${item.version} โดยไม่แก้ไขเหตุผลของนักศึกษา`,parentModal:dialog.parent,reasonLabel:decision==='reject'?'เหตุผลด้านความเป็นส่วนตัว/ความเหมาะสมของข้อความ (จำเป็น)':'',returnFocus:action,
            onConfirm:async reason=>{dialog.busy=true;try{await request(`/recommendations/${id}/${decision}`,{method:'POST',body:{version:item.version,...(decision==='reject'?{reason}:{})}});if(!alive()||ticket!==detailSerial)return;changed=true;showToast('บันทึกผลตรวจข้อความแล้ว','success');}catch(error){if(alive())dialog.message.textContent=error.message;throw error;}finally{dialog.busy=false;}},
            onClose:()=>{confirmation=null;if(changed)queueMicrotask(async()=>{if(alive()&&ticket===detailSerial){dialog.close();await load();}});},
          });
        },decision==='approve');dialog.footer.append(action);
      }
    }catch(error){if(alive()&&ticket===detailSerial){dialog.message.textContent=error.message;onError(error);}}
  }
  form.addEventListener('submit',event=>{event.preventDefault();load(1);});status.addEventListener('change',()=>load(1));
  return {load,dispose(){disposed=true;++serial;++detailSerial;confirmation?.();confirmation=null;root.replaceChildren();}};
}
