// Canonicalize EXPECTED source CHECKs with PostgreSQL's parser on empty TEMP
// relations, then compare to installed definitions. Never copies actual SQL as
// an expected contract and never alters a public table or any stored record.
const fs=require('node:fs');const path=require('node:path');
const {connectLocal}=require('./week2LocalDatabase');
const {checks}=require('../src/models/placement.schema');
async function main(){const db=await connectLocal();try{await db.query('BEGIN');const result={};
  for(const [kind,table] of [['recommendation','company_recommendations'],['reviews','company_recommendation_reviews']]){
    const probe='week2_expected_'+kind;await db.query(`CREATE TEMP TABLE ${probe} (LIKE public.${table}) ON COMMIT DROP`);
    for(const [name,sql]of Object.entries(checks[table]))await db.query(`ALTER TABLE pg_temp.${probe} ADD CONSTRAINT ${name} CHECK (${sql})`);
    const {rows:expected}=await db.query('SELECT conname,pg_get_expr(conbin,conrelid) expression FROM pg_constraint WHERE conrelid=$1::regclass',[`pg_temp.${probe}`]);
    const {rows:actual}=await db.query('SELECT conname,convalidated,pg_get_expr(conbin,conrelid) expression FROM pg_constraint WHERE conrelid=$1::regclass AND contype=\'c\'',[`public.${table}`]);
    if(expected.length!==actual.length||expected.some(e=>!actual.some(a=>a.conname===e.conname&&a.convalidated&&a.expression===e.expression)))throw Error('SOURCE_CHECK_MISMATCH_'+kind);
    result[kind]=Object.fromEntries(expected.map(e=>[e.conname,e.expression]));
  }
  await db.query('ROLLBACK');
  fs.writeFileSync(path.join(__dirname,'../src/services/placementReadinessExpected.js'),'// PostgreSQL 16 canonical expressions parsed from placement.schema.js; installed CHECKs compared at activation.\nmodule.exports = '+JSON.stringify(result,null,2)+';\n');
  console.log(JSON.stringify({expected_checks_verified:Object.values(result).reduce((n,x)=>n+Object.keys(x).length,0),public_data_writes:0}));
}catch(error){await db.query('ROLLBACK');throw error;}finally{await db.end();}}
main().catch(error=>{console.error(error.code||error.message);process.exitCode=1;});
