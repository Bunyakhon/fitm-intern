# S04 Matching Source Review

> **Historical Source Review ก่อน S03/S04 Improvements — 2 ธันวาคม 2026.** Source ปัจจุบันหลังงานรอบถัดไปเปลี่ยนเป็น Profile 30% + Resume 70%, มี Combined UI/actual explanation/fallback, matching-only technical token preservation และ Resume extraction compare-and-set แล้ว. เนื้อหา/สูตร 65/35/Line References ด้านล่างเก็บเป็นหลักฐานก่อนแก้ ไม่ใช่ Contract หรือผลตรวจปัจจุบัน. ดู [Current Handoff](../../HANDOFF_fitm-intern.md) และ [Manual Acceptance ล่าสุด](../testing/JOB_MATCHING_MANUAL_RETEST.md); ยังไม่ Execute Regression Tests/Runtime Acceptance.

วันที่ 2 ธันวาคม 2026 · Asia/Bangkok · Read-only Investigation · Working Tree ที่ HEAD d742c25 พร้อมงาน Week 3 เดิมที่ยังไม่ Commit

ระบบแนะนำงานใช้ **lexical TF-IDF + Cosine Similarity** จากข้อมูลที่บันทึกแล้ว ไม่ใช่ Semantic Model หรือคะแนนโอกาสได้งาน. สูตร **Profile 65% + Resume 35% มีจริงใน Backend/NLP เมื่อไม่ส่ง `source` และมีข้อความทั้งสองแหล่ง** แต่ Student UI ปัจจุบันมีปุ่ม Skills และ Resume ที่ส่ง `source` แยกกัน จึงไม่ได้ใช้สูตรรวมจากปุ่มเหล่านี้. รายงานนี้ไม่แก้ Algorithm, Weight, Threshold, NLP Pipeline หรือ Database และไม่รับรอง Runtime Accuracy.

## 1. Current Matching Architecture

| สถานะ | สิ่งที่พบจาก Source | หลักฐาน |
|---|---|---|
| IMPLEMENTED | Saved Skills/Related Skills → Backend → NLP TF-IDF/Cosine → Top-K Job Cards | [readMatchingStudent:19–29](../../backend/src/services/jobMatchingProfile.service.js#L19), [getMyJobMatches:173–290](../../backend/src/controllers/jobMatching.controller.js#L173), [rank_jobs:9–25](../../nlp-service/app/nlp/matching/similarity.py#L9) |
| IMPLEMENTED | PDF Text Extraction/OCR และอ่าน Resume text ที่พร้อมใช้งาน | [uploadResume:37–158](../../backend/src/controllers/studentProfile.controller.js#L37), [readStudentResume:54–70](../../backend/src/controllers/jobMatching.controller.js#L54) |
| PARTIALLY IMPLEMENTED | Combined Mode มีใน Backend/NLP แต่ไม่มี Student UI action ที่เรียกแบบไม่ส่ง `source` | [getMyJobMatches:201–234](../../backend/src/controllers/jobMatching.controller.js#L201), [match_jobs:15–25](../../nlp-service/app/services/job_matching_service.py#L15), [button handlers:2512–2513](../../frontend/src/pages/student_coop.js#L2512) |
| PARTIALLY IMPLEMENTED | Explanation DTO มีรายละเอียด แต่ UI ที่ใช้งานแสดงเพียงข้อความสั้นและ literal skill chips; renderer แบบละเอียดเป็นอีก module ที่ไม่พบ caller ใน Frontend ปัจจุบัน | [renderMatchingAnalysis/createJobCard:75–123](../../frontend/src/pages/studentJobRecommendations.js#L75), [renderMatchingAnalysis/createJobExplanation:24–87](../../frontend/src/pages/jobMatchingExplanation.js#L24), [active import:24](../../frontend/src/pages/student_coop.js#L24) |
| NOT IMPLEMENTED ในเส้นทางนี้ | Structured Required Skills comparison, Resume Skill Extraction/NER, synonym/translation/semantic embedding, proficiency weighting และ per-skill score attribution | [createCandidateSources/normalizeJobs:38–83](../../backend/src/controllers/jobMatching.controller.js#L38), [tokenize:32–56](../../nlp-service/app/nlp/common/preprocessing.py#L32), [build_vectorizer:9–19](../../nlp-service/app/nlp/matching/feature_extraction.py#L9), [explainJob:59–85](../../backend/src/services/jobMatchingExplanation.service.js#L59) |
| NEEDS RUNTIME VERIFICATION | Deployed Schema, saved data quality, tokenizer/OCR installation, actual API connectivity, Thai/English extraction quality และ Ranking relevance | Model/Source ยืนยัน Contract ได้ แต่รอบนี้ไม่เชื่อม DB ไม่เรียกบริการและไม่รันทดสอบ |

`POST /api/v1/resume-match` เป็นอีก endpoint ที่ใช้ `match_resume` และ settings ของตน ไม่ใช่ endpoint ที่ Student Backend เรียก. เส้นทางที่ตรวจในรายงานนี้คือ `/api/v1/job-matches`; ห้ามนำ Threshold/Sorting ของ legacy endpoint มาปนกัน. หลักฐาน: [requestJobMatches:30–47](../../backend/src/services/nlpMatching.client.js#L30), [post_resume_match:9–15](../../nlp-service/app/api/v1/resume_matching.py#L9), [match_resume:15–38](../../nlp-service/app/services/matching_service.py#L15).

## 2. End-to-End Data Flow

```mermaid
flowchart LR
  UI[Student Skills or Resume button] --> API[POST /api/job-matches/me]
  Profile[(Saved Profile and Skills)] --> API
  Files[(Resume extracted text)] --> API
  Jobs[(Eligible published jobs)] --> API
  API --> NLP[POST /api/v1/job-matches]
  NLP --> TF[Preprocessing then TF-IDF and Cosine]
  TF --> Rank[Threshold then Round then Sort then Top 10]
  Rank --> Explain[Backend validation and literal evidence]
  Explain --> Cards[Student Job Cards]
```

Frontend โหลด Saved Source ผ่าน `refreshJobMatchingSource`; หลัง Profile ส่ง event `saved/ready` จะ invalidate และอ่านใหม่ ไม่ใช้ร่างในฟอร์มเป็น Input. `loadJobMatches` ส่งเพียง `source` ไม่ส่ง skills/resume text หรือ weights จาก Browser. Backend อ่าน Owner จาก JWT แล้วสร้าง candidate/jobs เอง; NLP ไม่มีการอ่าน Database ใน `match_jobs`. หลักฐาน: [refreshJobMatchingSource/event handler:2343–2370](../../frontend/src/pages/student_coop.js#L2343), [loadJobMatches:2405–2460](../../frontend/src/pages/student_coop.js#L2405), [getMyJobMatches:14–21](../../frontend/src/api/jobMatching.api.js#L14), [getMyJobMatches:186–279](../../backend/src/controllers/jobMatching.controller.js#L186), [match_jobs:15–37](../../nlp-service/app/services/job_matching_service.py#L15).

คำตอบ NLP ถูกตรวจ schema version, job IDs ที่อยู่ใน request, IDs ไม่ซ้ำ, score finite ในช่วงที่ยอมรับ, precision 4 ตำแหน่ง, rank ต่อเนื่อง และลำดับ score/UUID ก่อน enrich และแสดงผล. Frontend ปฏิเสธผลที่ Session หรือ Saved Source version เปลี่ยนระหว่างรอ. หลักฐาน: [validateNlpResponse:87–130](../../backend/src/controllers/jobMatching.controller.js#L87), [loadJobMatches/sourceChanged:2412–2446](../../frontend/src/pages/student_coop.js#L2412).

## 3. Skills Matching Algorithm

- `readMatchingStudent` อ่าน `Student.id/major`, `profile.related_skills` และ `profileSkills` เฉพาะ `category='computer'`. ไม่ใช้ Language Skills, GPA, ที่อยู่, Education หรือ Draft; `major` ส่งเพื่อแสดงข้อมูล แต่ไม่ใช้ข้อความให้คะแนน/Eligibility Filter. หลักฐาน: [readMatchingStudent/matchingSource:4–29](../../backend/src/services/jobMatchingProfile.service.js#L4), [describeAnalysis:39–49](../../backend/src/services/jobMatchingExplanation.service.js#L39).
- `createCandidateSources` ล้าง control characters/whitespace, รวมชื่อ Computer Skills ที่ไม่ซ้ำด้วย JavaScript `Set` แล้วต่อ `related_skills` เป็นข้อความเดียว จำกัด 20,000 UTF-16 code units ด้วย `.slice`. ไม่ใช้ `proficiency` เป็น Weight และไม่ parse Related Skills เป็นชุด Skill ที่มีโครงสร้าง. Set นี้ยังแยกตัวพิมพ์ใหญ่เล็ก และไม่ deduplicate ชื่อที่ซ้ำใน Related Skills. หลักฐาน: [cleanCandidatePart/createCandidateSources:32–46](../../backend/src/controllers/jobMatching.controller.js#L32).
- Job Input คือ `title + category + description` เท่านั้น. ไม่มี Field-specific Weight หรือ Structured Required Skills ใน Payload; การพบชื่อใน Category/Title/Description มีผลผ่าน term frequency/IDF เช่นเดียวกับคำทั่วไป. หลักฐาน: [normalizeJobs:77–84](../../backend/src/controllers/jobMatching.controller.js#L77), [build_vectorizer:9–19](../../nlp-service/app/nlp/matching/feature_extraction.py#L9).
- Actual Scoring คือ TF-IDF/Cosine ไม่ใช่จำนวน Exact Skill Matches. `containsLiteralName` เป็น regex case-insensitive พร้อม whitespace normalization และ Unicode boundaries สำหรับ Explanation แยกต่างหาก; ไม่มี synonym เช่น SQL ↔ PostgreSQL หรือ Python ↔ FastAPI โดยอัตโนมัติ. หลักฐาน: [rank_jobs:17–25](../../nlp-service/app/nlp/matching/similarity.py#L17), [containsLiteralName:3–11](../../backend/src/services/jobMatchingExplanation.service.js#L3).
- ไม่มี Saved Computer Skills และ Related Skills ที่ให้ข้อความได้: Explicit Skills Mode ตอบ `422 MATCH_PROFILE_TEXT_REQUIRED`. มีข้อความแต่ไม่มีคำร่วมกับงาน: Cosine เป็น 0 และถูก Threshold กรอง; ไม่มีงานเข้าเกณฑ์จะคืน `200 matches:[]` โดยไม่เรียก NLP. หลักฐาน: [getMyJobMatches:207–214,270–279](../../backend/src/controllers/jobMatching.controller.js#L207), [match_jobs:27–37](../../nlp-service/app/services/job_matching_service.py#L27).

## 4. Resume Matching Algorithm

1. `uploadStudentResume` ส่ง multipart field `resume` ไป Owner API. Multer จำกัด MIME `application/pdf` และ 10 MiB, เก็บชื่อ UUID `.pdf` ใน `STORAGE_ROOT/students/<owner>/resume/`; Frontend ตรวจ extension เพิ่ม. หลักฐาน: [uploadStudentResume:38–45](../../frontend/src/api/studentProfile.api.js#L38), [createSingleFileUpload/resumeUpload:16–57](../../backend/src/middlewares/upload.middleware.js#L16), [getStudentStoragePaths:30–45](../../backend/src/config/storage.js#L30), [resumeValidation:2616–2620](../../frontend/src/pages/student_coop.js#L2616).
2. `uploadResume` insert/update Resume row เดิมใน transaction แล้วตั้ง `pending`, clear extracted text/method/time; หลัง commit จึงลบไฟล์เดิมตาม path guard และอ่านไฟล์ใหม่. หลักฐาน: [uploadResume:53–121](../../backend/src/controllers/studentProfile.controller.js#L53).
3. `extractResumeText` ใช้ `pdf-parse` `PDFParse.getText()`, ล้าง control characters/whitespace. `isUsableResumeText` ต้องมี normalized length ≥80 และอักษร `[A-Za-z0-9\u0E00-\u0E7F]` รวม ≥60; เป็น heuristic ความยาว ไม่ใช่ quality score ของข้อความ. หลักฐาน: [extractResumeText/isUsableResumeText:3–33](../../backend/src/services/resumeText.service.js#L3).
4. Native Text ไม่เข้า heuristic จึงเรียก `extractResumeWithOcr`. NLP OCR ตรวจ PDF signature/encryption, render **สูงสุด 5 หน้าแรก ที่ 150 DPI**, Tesseract `tha+eng`, คืนข้อความสูงสุด 20,000 ตัวอักษร. Default timeout ฝั่ง Backend 20 วินาที; failure/timeout คืนข้อความว่างให้ caller. หลักฐาน: [extractResumeWithOcr:1–24](../../backend/src/services/resumeOcr.client.js#L1), [post_resume_ocr/normalize_text:10–44](../../nlp-service/app/api/v1/resume_ocr.py#L10).
5. เก็บ `student_files.extracted_text` สูงสุด 20,000 code units, method `pdf_text/ocr`, status `ready/failed`, และ `extracted_at`; Upload สำเร็จได้แม้ Extraction failed. สถานะ `pending` อาจถูกอ่านระหว่างรอ extraction เพราะ metadata commit ก่อน. หลักฐาน: [uploadResume:123–158](../../backend/src/controllers/studentProfile.controller.js#L123), [StudentFile.init:53–69](../../backend/src/models/studentFile.model.js#L53).
6. `readStudentResume` อ่านเฉพาะ Owner Resume ที่ `ready` และผ่าน heuristic อีกครั้ง. ใช้ **ข้อความที่ extract ได้ทั้งหมดภายในเพดาน** ไม่ได้สกัดเฉพาะ Skills; ประวัติ/คำบรรยาย/ข้อความทั่วไปที่ผ่าน preprocessing จึงมีผลต่อ score ด้วย. หลักฐาน: [readStudentResume/createCandidateSources:38–70](../../backend/src/controllers/jobMatching.controller.js#L38).
7. NLP ลดตัวพิมพ์เป็น lower-case, แทนสัญลักษณ์นอก Thai/Latin/digits/whitespace ด้วยช่องว่าง, tokenize ด้วย PyThaiNLP `newmm`, กรอง Thai Stop Words และ English list `the,a,an,and,or,of,to,in,is,are,for,with`; จากนั้นส่ง tokens ให้ TF-IDF Unigrams. หาก import PyThaiNLP ไม่ได้จะใช้ whitespace split และไม่มี Thai Stop Words. ไม่มี stemming, translation หรือ Skill NER ในเส้นทางนี้. หลักฐาน: [clean_text/tokenize/tokenize_to_string:7–56](../../nlp-service/app/nlp/common/preprocessing.py#L7), [build_vectorizer:9–19](../../nlp-service/app/nlp/matching/feature_extraction.py#L9).

**Fallback ต้องแยกตาม Mode:** Explicit Resume อ่านไม่ได้/ไม่ ready/ไม่มี usable text → `422 MATCH_RESUME_TEXT_REQUIRED` ไม่มี silent fallback เป็น Skills. API ที่ไม่ส่ง `source` จะใช้ Profile เพียงแหล่งเดียวหาก Resume ใช้ไม่ได้; ถ้าทั้งคู่ไม่มีข้อความ → `422 MATCH_CANDIDATE_TEXT_REQUIRED`. เมื่อ NLP/network ใช้ไม่ได้จะส่ง error ไม่คืนอันดับสมมติ. หลักฐาน: [getMyJobMatches:201–234,291–303](../../backend/src/controllers/jobMatching.controller.js#L201).

Thai/English รองรับผ่าน character whitelist, dictionary tokenizer และ OCR language packs ตาม Source/Dockerfile แต่ไม่ใช่ bilingual semantic understanding. PDF font mapping, scanned pages, layout และ native text ที่ผ่าน length heuristic ทั้งที่อ่านผิดยังต้องตรวจจริง. หาก native text ผ่าน heuristic แล้วจะไม่เรียก OCR เพื่อแก้คุณภาพ. หลักฐาน: [preprocessing:21–49](../../nlp-service/app/nlp/common/preprocessing.py#L21), [uploadResume:126–136](../../backend/src/controllers/studentProfile.controller.js#L126), [Dockerfile:5–9](../../nlp-service/Dockerfile#L5).

## 5. Combined Matching Formula

กำหนด `P` = Profile text, `R` = Resume text, `J_j` = Job text. แต่ละการเรียก `rank_jobs(X,jobs)` สร้าง Vectorizer ใหม่และ fit corpus `[X,J_1,...,J_m]` ดังนั้น Profile และ Resume มี IDF/Vocabulary ของตนเอง ไม่ใช่การต่อข้อความแล้ว fit เพียงครั้งเดียว. หลักฐาน: [rank_jobs:17–24](../../nlp-service/app/nlp/matching/similarity.py#L17), [match_jobs:19–25](../../nlp-service/app/services/job_matching_service.py#L19).

ใช้ TF-IDF defaults ของ `TfidfVectorizer` ที่ Source ไม่ override: raw term count, smoothed IDF, L2 normalization, Unigrams และไม่มี sublinear TF. Dependency ที่ระบุคือ scikit-learn 1.6.1; ไม่ได้ยืนยัน installed version รอบนี้. หลักฐาน: [build_vectorizer:14–19](../../nlp-service/app/nlp/matching/feature_extraction.py#L14), [requirements.txt:7–8](../../nlp-service/requirements.txt#L7).

```text
N = จำนวน jobs + candidate 1 document
idf(t) = ln((1 + N)/(1 + df(t))) + 1
w(t,d) = count(t,d) * idf(t)
v(d) = w(d) / ||w(d)||_2
S_j = cosine(v(P), v(J_j))      # fit Profile corpus
R_j = cosine(v(R), v(J_j))      # fit Resume corpus แยกกัน
Combined_j = 0.65*S_j + 0.35*R_j
```

| Mode/Input | สูตรจริง |
|---|---|
| `source=skills` | `S_j` 100%; ไม่อ่าน Resume |
| `source=resume` | `R_j` 100%; Saved Profile ใช้ประกอบการแสดงผล ไม่เพิ่มคะแนน |
| ไม่ส่ง source และมีทั้งสอง text | `0.65*S_j + 0.35*R_j` |
| ไม่ส่ง source มีเพียงแหล่งเดียว | Cosine ของแหล่งนั้น 100% เพราะไม่ส่ง `resume_text` |
| ทั้งสองมี text แต่แหล่งหนึ่งถูก preprocessing จนเป็น zero vector | ยังใช้ 65/35 ไม่มี reweight ตาม surviving tokens |

หลักฐาน: [getMyJobMatches:201–234](../../backend/src/controllers/jobMatching.controller.js#L201), [match_jobs/_rank_or_zero:5–25](../../nlp-service/app/services/job_matching_service.py#L5). Empty vocabulary ของ corpus คืน zeros; ไม่ใช่ automatic recommendation fallback.

ไม่มี normalization แบบ min-max/softmax หรือ probability calibration หลัง weighted sum. เก็บงานที่ **raw score ≥0.05 ก่อน round**, ใช้ Python `round(score,4)` แล้วเรียง score มากไปน้อย/UUID string น้อยไปมากเมื่อ rounded score เท่ากัน, ให้ rank 1..n และตัด Top 10. Backend ตรวจผลซ้ำ; UI แสดง `score*100` ที่ 1 ตำแหน่งทศนิยม. หลักฐาน: [match_jobs:27–37](../../nlp-service/app/services/job_matching_service.py#L27), [TOP_K/MIN_SCORE:21–23](../../backend/src/controllers/jobMatching.controller.js#L21), [validateNlpResponse:87–127](../../backend/src/controllers/jobMatching.controller.js#L87), [createJobCard:96–103](../../frontend/src/pages/studentJobRecommendations.js#L96).

ทักษะเดียวกันใน Profile และ Resume ส่งอิทธิพลได้ทั้งสองช่องของ weighted sum; ไม่มี cross-source deduplication. ภายใน Profile มี Set ของชื่อ Computer Skills เท่านั้น ไม่ใช่ dedup tokens ใน Related Skills; Resume ใช้ term frequency ของข้อความทั้งส่วน. จึงไม่ใช่สูตรนับ Unique Skill Match ร่วมกัน. หลักฐาน: [createCandidateSources:38–46](../../backend/src/controllers/jobMatching.controller.js#L38), [match_jobs:20–25](../../nlp-service/app/services/job_matching_service.py#L20).

## 6. Database Tables and Columns

ตารางต่อไปนี้เป็น **Model/Association Contract จาก Source ไม่ใช่ผลตรวจ Live PostgreSQL**.

| Table / Model | Columns/Relationship ที่เกี่ยวข้อง | ใช้อย่างไร / หลักฐาน |
|---|---|---|
| `students` / `Student` | `id`, `major`; `profile`, `profileSkills` | Owner lookup; major เพื่อแสดงผล [readMatchingStudent:19–29](../../backend/src/services/jobMatchingProfile.service.js#L19) |
| `student_profiles` / `StudentProfile` | `student_id`, `related_skills` | ข้อความอิสระเข้า Profile candidate [model:62,89](../../backend/src/models/studentProfile.model.js#L62), [matchingSource:14](../../backend/src/services/jobMatchingProfile.service.js#L14) |
| `student_skills` / `StudentSkill` | `student_id`, `category`, `skill_name`, `proficiency`, `display_order`, `id`; alias `profileSkills` | ใช้ชื่อ category computer; proficiency แสดงผล [schema:59–62,95–100](../../backend/src/models/studentProfileAggregate.schema.js#L95), [defineRelationModels/associateRelations:31–78](../../backend/src/models/studentProfileAggregate.factories.js#L31), [registerStudentProfileAggregate:22–24](../../backend/src/models/registerStudentProfileAggregate.js#L22) |
| `student_files` / `StudentFile` | `student_id`, `file_type='resume'`, `storage_path`, `original_name`, `mime_type`, `file_size`, `extracted_text`, `extraction_method/status`, `extracted_at` | Metadata/Text; PDF bytes อยู่ filesystem; Model มี unique partial index Resume ต่อ Student [StudentFile.init:21–69](../../backend/src/models/studentFile.model.js#L21) |
| `job_postings` / `JobPosting` | `id`, `company_id`, `title`, `category`, `description`, `status`, `archived_at`, `expires_at`, `quota`, `compensation_text`, `work_days_per_week` | title/category/description เป็น score input; ส่วนอื่น filter/display [JobPosting.init:47–94](../../backend/src/models/jobPosting.model.js#L47), [normalizeJobs:77–84](../../backend/src/controllers/jobMatching.controller.js#L77) |
| `companies` / `Company` | `id`, `name`, `province`, `archived_at` และ contact fields ที่ query เลือก | Join/visibility/display ไม่ส่ง company name/contact เป็น score input [jobQuery:236–262](../../backend/src/controllers/jobMatching.controller.js#L236), [companyVisibilityWhere:59–60](../../backend/src/services/internthDevelopmentData.js#L59) |
| `job_posting_work_modes` / `JobPostingWorkMode` | `job_posting_id`, `mode` (`onsite/work_from_home/hybrid`) | แสดงผล ไม่ให้คะแนน [model:17–36](../../backend/src/models/jobPostingWorkMode.model.js#L17), [enrichMatches:160–162](../../backend/src/controllers/jobMatching.controller.js#L160) |

ไม่พบ Match Results persistence/history ใน handler นี้: score/rank คำนวณและส่ง response โดยไม่มี save. ไม่ใช้ placement history, Company Evaluation/S19 recommendation, การสมัครเก่า หรือ Collaborative Filtering เป็น Ranking Signal. ขอบเขตหลักฐาน: [getMyJobMatches:173–305](../../backend/src/controllers/jobMatching.controller.js#L173).

## 7. API Endpoints and Request Response

| Endpoint | Request / Response สำคัญ | หลักฐาน |
|---|---|---|
| GET `/api/job-matches/me/source` | JWT Student; `{matching_source:{major,related_skills,computer_skills}}` | [requireStudentActor/routes:7–25](../../backend/src/routes/jobMatching.routes.js#L7), [getMyJobMatchingSource:333–343](../../backend/src/controllers/jobMatching.controller.js#L333) |
| POST `/api/job-matches/me?source=skills` หรือ `resume` | Browser ส่ง mode query; ไม่มี body text. ไม่ส่ง source คือ Combined/Single-source fallback; ค่า `source=combined` ไม่ยอมรับ | [Frontend getMyJobMatches:14–21](../../frontend/src/api/jobMatching.api.js#L14), [Backend handler:176–234](../../backend/src/controllers/jobMatching.controller.js#L176) |
| Response Matching | `{matches:[{job_posting_id,score,rank,title,company,workModes,explanation,...}],matching_source,matching_analysis,development_listings:[]}` | [enrichMatches:133–164](../../backend/src/controllers/jobMatching.controller.js#L133), [handler:264–290](../../backend/src/controllers/jobMatching.controller.js#L264) |
| GET `/api/job-matches/me/jobs` | `q/category/province/page/company_id` และ backend compatibility `specialization`; `{jobs,page,limit:12,total}` ไม่มี Matching score/rank | [getPublishedJobs:7–11](../../frontend/src/api/jobMatching.api.js#L7), [listPublishedJobs:310–326](../../backend/src/controllers/jobMatching.controller.js#L310) |
| POST `/api/student-profile/resume` | Student JWT; multipart field resume; response file metadata + extraction status/method ไม่มี PDF text | [resume route:95–113](../../backend/src/routes/studentProfile.routes.js#L95), [uploadResume:150–158](../../backend/src/controllers/studentProfile.controller.js#L150) |
| Internal POST `/api/v1/job-matches` | `{schema_version:'job-matching.v1',candidate:{text,resume_text?},jobs:[{job_posting_id,text}],options:{top_k:10,min_score:0.05}}`; response `{schema_version,matches}` | [requestJobMatches:30–63](../../backend/src/services/nlpMatching.client.js#L30), [Candidate/JobMatchRequest/Response:6–81](../../nlp-service/app/schemas/job_matching.py#L6), [post_job_matches:9–11](../../nlp-service/app/api/v1/job_matching.py#L9) |
| Internal POST `/api/v1/resume-ocr` | multipart PDF; `{text,method:'ocr',page_count}` | [extractResumeWithOcr:5–19](../../backend/src/services/resumeOcr.client.js#L5), [post_resume_ocr:20–40](../../nlp-service/app/api/v1/resume_ocr.py#L20) |

Backend mount จริงคือ `/api/job-matches` และ `/api/student-profile`; FastAPI mount `/api/v1`. หลักฐาน: [app.js:70,87](../../backend/src/app.js#L70), [main.py:41–44](../../nlp-service/app/main.py#L41). Matching errors ได้แก่ 400 invalid source, 422 missing input, 404 student missing, NLP unavailable 503/timeout 504/invalid response 502; runtime DB errors อื่นอาจกลายเป็น 500. หลักฐาน: [handler:176–234,291–303](../../backend/src/controllers/jobMatching.controller.js#L176), [NlpMatching errors:3–26](../../backend/src/services/nlpMatching.client.js#L3).

## 8. Example Calculation

**ตัวอย่างคำนวณทางคณิตศาสตร์แบบมีเงื่อนไข ไม่ใช่ผลจากระบบที่รันจริง**. ผู้ใช้ให้เพียงชื่อ Job A/B/C จึงยังคำนวณคะแนนจริงไม่ได้: ระบบต้องใช้ category/description ของทุกงานและ tokenizer output ด้วย. เพื่ออธิบายสูตร กำหนด Job texts สมมติต่อไปนี้เท่านั้น ไม่สร้างข้อมูลลง DB และไม่เรียก NLP.

```text
P = Python SQL Docker Linux Networking
R_base = Python FastAPI PostgreSQL Docker REST API
R = R_base ซ้ำ 3 ครั้ง คั่นด้วยช่องว่าง
A.title = Backend Developer
A.category = Software Development
A.description = Python SQL Docker FastAPI PostgreSQL REST API
B.title = Network Engineer
B.category = Network & Infrastructure
B.description = Linux, Networking...
C.title = Graphic Designer
C.category = design  # legacy category สมมติที่ published query ไม่ได้ตัดออกด้วย category
C.description = Photoshop Illustrator
```

รายการ Resume สั้นที่โจทย์ให้เพียงอย่างเดียวยังไม่ผ่าน usable-text length heuristic; ถ้าเป็นข้อความทั้งไฟล์ตามนั้น Explicit Resume จะตอบ 422. ในตัวอย่างทางคณิตศาสตร์นี้จึงกำหนด Resume สมมติเป็นวลีเดิมซ้ำ 3 ครั้ง (125 characters/108 meaningful characters) เพื่ออธิบายขั้นให้คะแนนโดยไม่เพิ่มคำใหม่. ไม่ใช่คำแนะนำให้เขียน Resume ซ้ำหรือผลอัปโหลดจริง. หลักฐาน gate: [isUsableResumeText:11–14](../../backend/src/services/resumeText.service.js#L11), [Resume branch:215–222](../../backend/src/controllers/jobMatching.controller.js#L215).

สมมติ **หลัง tokenize ได้ English tokens ตามคำที่เว้นวรรคตรงทั้งหมด**; ไม่อ้างว่าเป็น output ของ PyThaiNLP ที่ติดตั้งจริง. ใช้ P 5 tokens, R 6 distinct tokens ที่มี term frequency=3 ทุกคำ; A 11 tokens; B 6 tokens โดย `network` ซ้ำสองครั้งจาก title/category; C 5 tokens. `network` กับ `networking` เป็นคนละ feature เพราะไม่มี stemming. สูตรอ้างอิง [normalizeJobs:77–84](../../backend/src/controllers/jobMatching.controller.js#L77), [clean_text/tokenize:24–51](../../nlp-service/app/nlp/common/preprocessing.py#L24), [build_vectorizer:14–19](../../nlp-service/app/nlp/matching/feature_extraction.py#L14).

แต่ละ corpus มี N=4. กำหนด `a=1+ln(5/3)=1.5108256` สำหรับ term ที่อยู่ 2 documents และ `b=1+ln(5/2)=1.9162907` สำหรับ term ที่อยู่ document เดียว.

- Profile corpus: A ร่วมกับ P คือ python/sql/docker; B ร่วมคือ linux/networking; C ไม่มีคำร่วม. `||P||=sqrt(5)*a`, `||A||=sqrt(3*a²+8*b²)`, `||B||=sqrt(2*a²+6*b²)` โดย 6 มาจาก `network` count=2 และ engineer/infrastructure count=1.
- Resume corpus fit ใหม่: A ร่วมกับ R 6 terms; sql กลายเป็น term ที่อยู่ A document เดียว. `||R||=3*sqrt(6)*a`, `||A||=sqrt(6*a²+5*b²)`; ตัวคูณ 3 จากการซ้ำทั้งวลีหักล้างใน Cosine/L2 normalization จึงได้สูตร R_A ในตาราง. B/C ไม่มีคำร่วม.

| Job | Skills Score ตามสมมติฐาน | Resume Score ตามสมมติฐาน | Combined จาก component ที่ยังไม่ round |
|---|---|---|---|
| A | `3*a/(sqrt(5)*sqrt(3*a²+8*b²)) ≈ 0.3367794` | `sqrt(6)*a/sqrt(6*a²+5*b²) ≈ 0.6536308` | `0.65*S_A+0.35*R_A ≈ 0.4476774` → **0.4477** |
| B | `2*a/(sqrt(5)*sqrt(2*a²+6*b²)) ≈ 0.2620192` | 0 | `0.65*S_B ≈ 0.1703125` → **0.1703** |
| C | 0 | 0 | 0 → ถูกกรองด้วย 0.05 |

ภายใต้สมมติฐานนี้ Skills Ranking = A, B; Resume Ranking = A; Combined Ranking = A, B. UI จะเห็น Combined 44.8% /17.0% **หากมีการเรียก API แบบไม่ส่ง source**; ปุ่มปัจจุบันจะแสดงผลของ mode ที่เลือก. เปลี่ยน Job text, corpus, tokenizer หรือเกิดคำซ้ำมากขึ้นอาจเปลี่ยนคะแนน/อันดับ จึงต้องใช้ payload และ environment จริงเพื่อยืนยัน. ไม่ใช่หลักฐาน Runtime Acceptance. ขั้นตอน threshold/round/ranking อ้างอิง [match_jobs:27–37](../../nlp-service/app/services/job_matching_service.py#L27).

## 9. จุดแข็งของระบบปัจจุบัน

- ใช้ Saved Owner Projection ร่วมกันระหว่าง Source display และการคำนวณ ไม่เอา proficiency/draft มาสร้าง weights โดยพลการ [readMatchingStudent:19–29](../../backend/src/services/jobMatchingProfile.service.js#L19), [Profile event handler:2365–2370](../../frontend/src/pages/student_coop.js#L2365).
- แยก Explicit Skills/Resume และ automatic fallback สำหรับ API default ชัดเจน; server สร้าง input เอง [getMyJobMatches:176–234](../../backend/src/controllers/jobMatching.controller.js#L176).
- NLP Schema/Backend validation และ UUID tie-break ทำให้ Contract/อันดับตาม rounded score ตรวจสอบได้; ไม่ใช้ random ranking [JobMatchRequest:53–66](../../nlp-service/app/schemas/job_matching.py#L53), [validateNlpResponse:87–130](../../backend/src/controllers/jobMatching.controller.js#L87), [match_jobs:27–37](../../nlp-service/app/services/job_matching_service.py#L27).
- มี Thai/English tokenizer และ OCR fallback พร้อมขอบเขตขนาด/หน้า; Extraction failure ไม่ทำลายข้อเท็จจริงว่าเก็บไฟล์สำเร็จ [uploadResume:123–158](../../backend/src/controllers/studentProfile.controller.js#L123), [post_resume_ocr:20–40](../../nlp-service/app/api/v1/resume_ocr.py#L20).
- Explanation ระบุชัดว่า literal evidence ไม่ใช่ Required Skills หรือ feature contribution และเปอร์เซ็นต์ไม่ใช่โอกาสได้งาน [LIMITATIONS/explainJob:14–85](../../backend/src/services/jobMatchingExplanation.service.js#L14), [active renderMatchingAnalysis:75–81](../../frontend/src/pages/studentJobRecommendations.js#L75).

## 10. Job Data Matching Quality และข้อจำกัด

| ประเด็น | พฤติกรรมจริงจาก Source |
|---|---|
| ประกาศที่นำมาคำนวณ | `published`, `archived_at IS NULL`, expiry NULL หรือ **มากกว่า** now; expiry เท่ากับ now ถือว่าหมดอายุ. Company ต้องไม่ archived. Known Development IDs ถูกกันนอก development database guard; ใน development อาจเข้า scoring ได้ [publishedJobWhere:5–7](../../backend/src/services/jobEligibility.js#L5), [companyVisibilityWhere/isDevelopmentDatabase:52–60](../../backend/src/services/internthDevelopmentData.js#L52), [handler query:262](../../backend/src/controllers/jobMatching.controller.js#L262). |
| ปิดรับ/เต็มจำนวน | withdrawn/expired/rejected/pending ถูกตัดด้วย status; ไม่พบ available seats/accepted count/quota exhaustion filter. `quota` เป็นจำนวนตามประกาศที่แสดง ไม่ใช่ที่ว่างคงเหลือ. หากยัง published แต่เต็มจำนวนในโลกจริง Source นี้ไม่สามารถทราบเอง [publishedJobWhere:5–7](../../backend/src/services/jobEligibility.js#L5), [createJobCard:108–115](../../frontend/src/pages/studentJobRecommendations.js#L108). |
| หมวดหมู่ | เข้า score เป็นข้อความ ไม่มี dedicated category bonus/penalty หรือ eligibility gate. การเอา legacy options ออกจาก dropdown ไม่เปลี่ยน Matching candidate query [normalizeJobs:77–84](../../backend/src/controllers/jobMatching.controller.js#L77), [jobQuery:236–262](../../backend/src/controllers/jobMatching.controller.js#L236). |
| จังหวัด/บริษัท/รูปแบบงาน | Province ใช้ Search Filter ใน browsing endpoint; work mode แสดงผลแต่ไม่ได้เป็น score หรือ filter ใน Matching request นี้. Company identity ใช้ join/visibility; company name ไม่อยู่ใน score input. หากคำเหล่านี้อยู่ใน description เองก็ยังมีผลเป็น text feature [normalizeJobs/enrichMatches:77–83,153–162](../../backend/src/controllers/jobMatching.controller.js#L77), [jobSearchConditions:32–47](../../backend/src/services/jobSearchFilters.js#L32). |
| ประวัติสถานประกอบการ | ไม่มีการเพิ่มคะแนนจากประวัติฝึกงาน/ผลประเมิน/คำแนะนำรุ่นพี่ใน handler นี้ [getMyJobMatches:173–290](../../backend/src/controllers/jobMatching.controller.js#L173). |
| Explanation เทียบกับ score | ใช้ Saved Source และ raw Job fields เดียวกันเป็น evidence แต่ Literal regex ไม่ใช่ tokenizer ของ NLP. Skills chips อาจแสดงจาก Profile แม้ Resume Mode ซึ่ง DTO บอก `included_in_input=false`; active card ไม่แสดง flag/reason นี้. ไม่ควรตีความ chips ว่าคือส่วนที่เพิ่มคะแนน [describeAnalysis/explainJob:24–85](../../backend/src/services/jobMatchingExplanation.service.js#L24), [createJobCard:117–123](../../frontend/src/pages/studentJobRecommendations.js#L117). |
| ข้อความที่เห็นเทียบกับ Input | Development `display_description` อาจเป็น Skills/Work summary ส่วน Input ใช้ raw description ทั้งก้อน รวม provenance/ข้อความประกอบ หากมี. ข้อความที่ไม่เกี่ยวกับเนื้องานจึงมีผลต่อ vector ได้ [jobDisplayInformation:116–124](../../backend/src/services/internthDevelopmentData.js#L116), [normalizeJobs:82](../../backend/src/controllers/jobMatching.controller.js#L82), [createJobCard:126](../../frontend/src/pages/studentJobRecommendations.js#L126). |
| ความหมายเปอร์เซ็นต์ | Lexical similarity ที่ round แล้วคูณ 100 ไม่ใช่ probability, proficiency, eligibility หรือ hiring chance; ค่าขึ้นกับ corpus ที่ fit รอบนั้น [rank_jobs:17–24](../../nlp-service/app/nlp/matching/similarity.py#L17), [createJobCard:96–103](../../frontend/src/pages/studentJobRecommendations.js#L96). |

งานไม่เกี่ยวข้องอาจได้คะแนนเมื่อมีคำทั่วไป/คำซ้ำ/technical terms ที่บังเอิญร่วมกัน; ตัวกรอง stopwords จำกัด, ไม่มี negation handling เช่น “ไม่จำเป็นต้องรู้ Python”, ไม่มี structured must-have constraints. Thai “ฐานข้อมูล” กับ English “database” ไม่ได้ถูกแปลเป็น feature เดียวโดยอัตโนมัติ. ขอบเขตหลักฐาน: [clean_text/tokenize:17–51](../../nlp-service/app/nlp/common/preprocessing.py#L17), [build_vectorizer:14–19](../../nlp-service/app/nlp/matching/feature_extraction.py#L14), [normalizeJobs:77–83](../../backend/src/controllers/jobMatching.controller.js#L77).

## 11. Potential Bugs จาก Static Review

รายการนี้ยังไม่ได้ reproduce และไม่ได้แก้; **NEEDS RUNTIME VERIFICATION** สำหรับผลกระทบจริง.

| ลำดับ | Finding / เงื่อนไข / ผลกระทบที่เป็นไปได้ | หลักฐาน |
|---|---|---|
| P1 | **Resume replacement race:** A และ B upload ใกล้กัน update Resume row เดียว; metadata transaction ปล่อย lock ก่อน extraction. A ที่ช้ากว่าอาจ update `extracted_text/status` ของ B โดยไม่เทียบ storage_path/version ทำให้ PDF ใหม่กับข้อความเก่าไม่ตรงกัน หรือ failed ทับ ready. unique index ต่อ Student ไม่ป้องกัน stale extraction update นี้ | [uploadResume:65–109,123–148](../../backend/src/controllers/studentProfile.controller.js#L65), [StudentFile unique index:64–69](../../backend/src/models/studentFile.model.js#L64) |
| P1 | **Loss of technical symbols:** `C++`, `C#` กลายเป็น `c`; `.NET` สูญเสีย dot และ `Node.js` ถูกแยก. เกิด token collisions/false matches แม้ Literal Explanation แยก C/C++/C# ได้ | [clean_text/_CLEAN_PATTERN:21–29](../../nlp-service/app/nlp/common/preprocessing.py#L21), [containsLiteralName:5–11](../../backend/src/services/jobMatchingExplanation.service.js#L5) |
| P2 | **Mode/Explanation integration gap:** ผู้ใช้ UI ยังเรียก Combined ไม่ได้; detailed renderer ไม่ถูกใช้ จึงไม่เห็น weights/input/source flags และอาจเข้าใจ Profile chips ใน Resume Mode เป็นเหตุผลคะแนน | [button handlers:2512–2513](../../frontend/src/pages/student_coop.js#L2512), [active renderer:75–123](../../frontend/src/pages/studentJobRecommendations.js#L75), [unused detailed exports:24,63](../../frontend/src/pages/jobMatchingExplanation.js#L24) |
| P2 | **NLP response body timeout gap:** timeout ถูก clear หลัง `fetch` คืน headers ก่อน `response.json()`; หาก body ค้าง การรับ JSON ไม่อยู่ใน timer guard เดิม | [requestJobMatches:38–63](../../backend/src/services/nlpMatching.client.js#L38) |
| P2 | **Default service URL ไม่ตรงกัน:** Matching ใช้ `http://nlp-service:8000`, OCR ใช้ `http://localhost:8000` เมื่อไม่ตั้ง `NLP_SERVICE_BASE_URL`; ใน container topology บางแบบ OCR อาจล้มเหลวแม้ Matching ใช้ได้. ไม่ได้อ่าน secrets หรือยืนยัน deployment ว่า unset | [getNlpMatchingConfig:11–17](../../backend/src/config/nlp.js#L11), [extractResumeWithOcr:11–12](../../backend/src/services/resumeOcr.client.js#L11) |

การไม่กรอง full quota และการไม่รองรับ synonym เป็น **ข้อจำกัดปัจจุบัน ไม่ใช่นโยบายใหม่ที่ให้เพิ่มเอง**. สูตร 65/35 เป็น implementation ที่ตรวจพบ ไม่ใช่หลักฐานว่า weights เหมาะสมกับนักศึกษา/ตลาดงานจริง.

## 12. แนวทางปรับปรุงตามความสำคัญ

ข้อเสนอต่อไปนี้เป็น **NOT IMPLEMENTED ในงานรอบนี้** และไม่ใช่การอนุญาตแก้ Algorithm ต่อโดยอัตโนมัติ.

1. **P1 — ตรวจและปิด Resume extraction race** ด้วย immutable file/version identity และ conditional update; ให้ผล extraction ผูกกับไฟล์ที่อ่านจริง. อ้างอิง Finding P1 ในข้อ 11.
2. **P1 — ตรวจ technical token regression** กับ C/C++/C#/.NET/Node.js, Thai/English และ negation ก่อนเสนอแก้ cleaning/tokenization; รักษาตัวอย่างยืนยันเพื่อไม่ปรับ pipeline จากความรู้สึก. อ้างอิง `clean_text` L21–29 และ Literal regex ที่ยกในข้อ 11.
3. **P2 — ตัดสินใจ UX ของ Combined และ Explanation** ว่าจะเปิด action/แสดงข้อมูลใด โดยคง separation ของ Recommendation vs Eligibility และไม่อ้างเปอร์เซ็นต์เป็นโอกาสได้งาน. ปัจจุบัน UI ยังมีเฉพาะสอง modes ตามข้อ 1/7.
4. **P2 — ทำ relevance evaluation บนชุดข้อมูลที่ได้รับอนุญาต** พร้อมผู้ใช้ระบุ relevant jobs, Precision@K/Recall@K หรือ nDCG; จึงพิจารณาปรับ Weight/Threshold/alias/structured skill features. การมี Source/สูตรไม่แทน evaluation; ไม่ปรับค่ารอบนี้.
5. **P2 — ปรับ service reliability ตามงานที่อนุญาตภายหลัง:** timeout ครอบคลุม body และ service URL config ร่วม; ตรวจ OCR หน้า/เวลา/ข้อความที่ถูก truncate ด้วยข้อมูลจริง. อ้างอิง Finding P2 และข้อ 4.
6. **P3 — พิจารณา field-aware text/alias/required-skills schema เฉพาะเมื่อมี Requirement:** แยก provenance noise ออกจากเนื้องาน, นิยาม role ของ category/province/work mode/quota ก่อนเพิ่ม rules. ต้องมีข้อมูลธุรกิจและ validation รองรับ ไม่เพิ่ม schema หรือแปลงเป็น Mandatory Eligibility เองจากรายงานนี้. อ้างอิงข้อ 6/10.

## 13. ความสอดคล้องกับ S04 และทฤษฎีโครงงาน

**IMPLEMENTED ใน Source:** Saved Skills/Resume recommendation มี Candidate/Job text, tokenization/stopwords, TF-IDF และ Cosine จริง; `rank_jobs` ใช้ `fit_transform` และ `cosine_similarity` โดยตรง. จึงสอดคล้องกับทฤษฎี lexical TF-IDF/Cosine ในระดับ implementation ไม่ใช่ ML classifier/LLM. หลักฐาน: [build_vectorizer:14–19](../../nlp-service/app/nlp/matching/feature_extraction.py#L14), [rank_jobs:17–25](../../nlp-service/app/nlp/matching/similarity.py#L17).

**PARTIALLY IMPLEMENTED:** Combined มี API/NLP แต่ไม่มี UI action; Explanation detailed module ไม่เชื่อมกับ active cards. **NOT IMPLEMENTED ใน flow นี้:** Semantic skill understanding/NER, proficiency-based scoring, per-skill contribution และ live remaining quota. **NEEDS RUNTIME VERIFICATION:** ความแม่นยำ/ความเกี่ยวข้อง, extraction ภาษาไทย/อังกฤษ, connectivity, saved data/model/live schema alignment และ End-to-End Manual Acceptance. หลักฐานแต่ละประเด็นอยู่ในข้อ 1, 4, 10 และ 11.

Requirement Matrix เดิมใช้ ID `2.3.1.1 (4)` สำหรับ Resume-based recommendations ไม่ได้ใช้คำว่า S04 ตรงตัว และมี status/gap ของช่วงประวัติ. Source ปัจจุบันมี expiry filter แล้ว จึงไม่ยก historical gap ว่า “ยังไม่มี expiry filter” มาเป็น finding ใหม่ และไม่ยก historical tests เป็นผลตรวจรอบนี้. หลักฐาน: [requirement-matrix.json:85–94](../audits/evidence/requirement-matrix.json#L85), [publishedJobWhere:5–7](../../backend/src/services/jobEligibility.js#L5). รายงานนี้เทียบ S04 ตามคำขอปัจจุบันกับ Source ไม่ได้ตรวจรับหรือเปลี่ยน Requirement Matrix.

**Tests: NOT RUN — USER-OWNED TESTING.** ไม่มีการ Execute Matching/NLP/OCR, API, Database, Browser, build หรือ Test Suite. Example เป็นเพียง arithmetic ตามสมมติฐานที่ระบุ ไม่ใช่ synthetic runtime test หรือผลจากระบบจริง. Matching Source ทั้งหมดคงเดิม; Source implementation ที่มีอยู่ไม่ได้ยืนยัน behavior/accuracy ว่าผ่านการตรวจรับ.
