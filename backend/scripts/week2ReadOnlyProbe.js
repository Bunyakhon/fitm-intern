// ORM query integration against local existing company/job data, with an
// explicitly injected in-memory student boundary. This is NOT signed-in API or
// real-account acceptance. All database transactions in this probe are READ ONLY.
const {randomUUID}=require('node:crypto');const {connectLocal}=require('./week2LocalDatabase');
async function main(){const target=await connectLocal();await target.end();process.env.DB_HOST='127.0.0.1';const m=require('../src/models');
try{const id=randomUUID(),claims={id,student_id:'isolated-probe',actor_type:'student',role:'student',exp:Date.now()/1000+60,iat:Date.now()/1000-1};
const fixture={...m,AdminAccountControl:undefined,Student:{findByPk:async()=>({id,student_id:'isolated-probe',track:'co_op'})}};
const service=require('../src/services/studentCompanyDirectory.service').createStudentCompanyDirectoryService(fixture);
const summary=await service.summary(claims),list=await service.list(claims,{page:'999'});
const result={fixture_authentication:true,read_only:true,summary:{companies:summary.companies,jobs:summary.jobs,provinces:summary.provinces},list_count:list.items.length,page:list.pagination.page,total:list.pagination.totalItems};
if(list.items[0]){const detail=await service.detail(claims,list.items[0].id),jobs=await service.jobs(claims,list.items[0].id,{page:'1'});result.detail_has_company=!!detail.company;result.company_jobs=jobs.items.length;}
const filtered=await service.list(claims,{q:'Network',page:'1'});result.filtered_total=filtered.pagination.totalItems;
const selected=Object.fromEntries(['JobPostingReview','CoopWorkLocation','CompanyRecommendation','CompanyRecommendationReview'].map(name=>[name,m[name]]));
await require('../src/db/initialize').inspectColumns({models:selected,query:m.sequelize.query.bind(m.sequelize),getQueryInterface:()=>m.sequelize.getQueryInterface()});result.model_columns_defaults='matched';
const [{count}]=await m.sequelize.query("SELECT count(*)::int count FROM pg_constraint WHERE conrelid IN ('public.job_posting_reviews'::regclass,'public.coop_work_locations'::regclass,'public.company_recommendations'::regclass,'public.company_recommendation_reviews'::regclass) AND NOT convalidated",{type:m.Sequelize.QueryTypes.SELECT});result.unvalidated_constraints=count;
console.log(JSON.stringify(result));}finally{await m.sequelize.close();}}
main().catch(error=>{console.error(JSON.stringify({error:error.original?.code||error.code||error.name,message:error.original?'Local query integration failed':error.message}));process.exitCode=1;});
