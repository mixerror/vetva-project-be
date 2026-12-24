# Vetva Backend API (สำหรับ frontend)
 
อ้างอิงจาก `supabase/migrations/` ถึง `harden_functions`
 
## 1. การเชื่อมต่อ
 
ใช้ Project URL กับ publishable (anon) key ผ่าน environment variable
ห้ามใช้ secret / service_role key ใน frontend และห้าม commit `.env`
 
```ts
import { createClient } from '@supabase/supabase-js'
 
const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY)
```
 
## 2. บทบาท
 
| บทบาท | คือ |
|---|---|
| anon | ยังไม่ล็อกอิน |
| ทีม | ล็อกอินแล้ว 1 บัญชีต่อ 1 ทีม |
| Staff | `user_roles.role = 'staff'` |
| Admin | `user_roles.role = 'admin'` (ได้สิทธิ์ของ Staff ด้วย) |
 
backend เป็นผู้เพิ่ม role ด้วย SQL ใช้ `rpc('is_admin')`, `rpc('is_staff')` เลือกหน้าที่จะแสดง
 
## 3. สิทธิ์ตามตาราง
 
R = อ่าน, C = เพิ่ม, U = แก้, D = ลบ
 
| ตาราง | anon | ทีม | Staff | Admin |
|---|---|---|---|---|
| teams | - | R C ของตัวเอง, U ก่อนส่ง | R ทั้งหมด | R U ทั้งหมด |
| members | - | R U ของตัวเอง, C D ก่อนส่ง | R ทั้งหมด | R U ทั้งหมด |
| settings | R (ยกเว้น `workshop_details`, `final_details`) | เหมือน anon | R ทั้งหมด | R C U |
| submissions | - | R ของตัวเอง, C U ตามเงื่อนไขข้อ 6 | R | R |
| payments | - | R ของตัวเอง, C ตามเงื่อนไขข้อ 7 | R | R (ตรวจผ่าน `review_payment`) |
| selections | - | R ของตัวเองหลังวันประกาศผล | R | R C U D |
| submission_reviews | - | - | - | R C U |
| score_criteria | - | - | R | R C U D |
| scores | - | - | R C U | R C U |
| mentor_appointments | - | R ของตัวเอง | - | R C U D |
| pitch_slots | - | R ห้องของตัวเอง | R | R C U D |
| winners | R เมื่อประกาศแล้ว | เหมือน anon | เหมือน anon | R C U D |
| sponsors, sponsor_tiers | R | R | R | R C U D |
| activity_log | - | - | - | R |
| email_log | - | - | R | R |
 
**ข้อควรระวัง:** U หรือ D ที่ RLS ไม่อนุญาต จะได้ 0 แถวโดยไม่มี error ให้ต่อ `.select()` แล้วเช็กจำนวนแถว
 
## 4. สมัครทีม
 
ลำดับ: sign up → สร้าง `teams` → เพิ่ม `members` 3–4 คน → ติ๊กยินยอม → `submit_registration`
 
```ts
const { data: team, error } = await supabase
  .from('teams')
  .insert({ user_id: user.id, name })
  .select()
  .single()
 
await supabase.from('members').insert({
  team_id: team.id,
  is_primary_contact: true,
  name, school, grade, tel, email, food_allergy,
  parent_name, parent_tel, province, travel_method,
})
 
await supabase.from('teams')
  .update({ terms_accepted_at, parents_accepted_at, camera_accepted_at })
  .eq('id', team.id)
 
const { error: submitError } = await supabase.rpc('submit_registration')
```
 
- ชื่อทีมห้ามซ้ำ (ไม่สนตัวพิมพ์เล็กใหญ่และช่องว่างหัวท้าย)
- `tel`, `parent_tel` เป็นตัวเลข 9–10 หลัก
- ทุกช่องของสมาชิกต้องกรอก ไม่แพ้อาหารให้ส่ง `ไม่มี`
- ผู้ติดต่อหลักมีได้ 1 คน
- เปิดรับสมัครหรือไม่ ดูที่ `settings.registration_open`
 
## 5. หลังส่งใบสมัคร
 
- แก้ `teams` ไม่ได้ เพิ่มหรือลบสมาชิกไม่ได้
- ล็อกชื่อ โรงเรียน ชั้น ชื่อผู้ปกครอง และผู้ติดต่อหลัก (`roster_locked`)
- ยังแก้เบอร์ อีเมล อาหารที่แพ้ เบอร์ผู้ปกครอง จังหวัด วิธีเดินทางได้
- Admin แก้สมาชิกได้ทุกช่อง และระบบบันทึก `activity_log`
- ไม่มีการลบทีมจาก client (ตรวจแล้ว ไม่มี policy ลบทีม)
 
## 6. ส่งงาน
 
| รอบ | เงื่อนไข | ช่อง |
|---|---|---|
| 1 | ก่อน `round1_deadline` | `video_url`, `video_public_confirmed: true` |
| 2 | อยู่ใน top50, สลิปผ่านแล้ว, ก่อน `round2_deadline` | `video_url`, `proposal_url`, `slides_url` |
 
`video_url` ต้องเป็นลิงก์ https ของ YouTube หรือ Google Drive
เช็กสิทธิ์รอบสองด้วย `rpc('can_submit_round2', { p_team_id })`
 
```ts
await supabase.from('submissions').upsert(
  { team_id, round: 1, video_url, video_public_confirmed: true },
  { onConflict: 'team_id,round' },
)
```
 
## 7. จ่ายเงิน
 
1. เช็ก `rpc('can_submit_slip', { p_team_id })`
2. อัปโหลดเข้า bucket `slips` (private) ที่ path `<team_id>/<filename>` รับ JPG/PNG ไม่เกิน 5 MB
3. เพิ่มแถวใน `payments` ด้วย `team_id` และ `slip_path`
 
เปิดดูสลิปด้วย `createSignedUrl`
 
## 8. RPC
 
| ฟังก์ชัน | ผู้ใช้ | hint ที่อาจได้ |
|---|---|---|
| `submit_registration()` | ทีม | `no_team`, `already_submitted`, `registration_closed`, `team_size`, `no_primary_contact`, `terms_missing`, `parents_missing`, `camera_missing` |
| `review_payment(p_payment_id, p_decision, p_reference_no, p_reason)` | Admin | `not_admin`, `not_found`, `already_reviewed`, `invalid_decision`, `reference_required`, `reference_duplicate`, `reason_required` |
| `can_submit_slip(p_team_id)` | ล็อกอินแล้ว | คืน boolean |
| `can_submit_round2(p_team_id)` | ล็อกอินแล้ว | คืน boolean |
| `my_room()` | ทีม | คืนเลขห้อง |
| `is_admin()`, `is_staff()` | ล็อกอินแล้ว | คืน boolean |
 
hint จาก trigger: `team_full`, `roster_locked`, `score_over_max`, `judge_count_missing`, `judge_over_count`
อ่านค่าจาก `error.hint` ส่วน `error.message` เป็นข้อความภาษาไทย รายละเอียดอยู่ใน `errors.md`
 
## 9. TypeScript types
 
```bash
npx supabase gen types typescript --project-id apkbefjfqmbiremnygmm > database.types.ts
```
 
## ยังไม่ได้ทำ
 
| เรื่อง | สเปก | มีอะไรแล้ว | ขาดอะไร | ต้องเสร็จก่อน | เจ้าของ |
|---|---|---|---|---|---|
| ปิด/กู้คืนทีม | - | - | `teams.deactivated_at`, `deactivate_team` / `reactivate_team` (Admin; `not_admin`, `not_found`, `already_deactivated`), action `team_deactivated` / `team_reactivated`, ซ่อนจากทีมและ Staff, `my_team_status()` | ก่อน frontend ทำปุ่มลบทีม | |
| อีเมลยืนยันสมัคร | F28 | `email_log` | Resend, DNS, secret, Edge Function | ก่อนเปิดรับสมัคร | |
| Reminder email | F28 | `email_log` | ฟังก์ชันส่งอีเมล, cron | ก่อน 13 ก.พ. | |
| ความพร้อมก่อนเปิด | - | - | CAPTCHA, ล้างข้อมูล TEST_, backup/ย้ายบัญชี, Site URL | ก่อนเปิดรับสมัคร | |
| Sheet sync และ CSV | F27 | `scores`, `submissions` | view (ไม่มีเบอร์ ผู้ปกครอง อาหารที่แพ้), export | หลัง 13 ก.พ. ก่อนกรรมการตรวจ | |
| คะแนนรวมและ Dashboard | F27, F17 | ตารางคะแนน | view คะแนนรวม/เฉลี่ย, ตัวเลขสรุป | ก่อน 7 มี.ค. | |
| เรียกทีมสำรอง | F30 | `selections.reserve_order`, `called_at` | การเรียกทีมถัดไป | ก่อน 11 มี.ค. (รอคอมพิ) | |
| top20 ต้องมี top50 | F32 | ร่าง migration (ยังไม่ commit) | ทดสอบและ merge | ก่อน 24 มี.ค. (รอคอมพิ: ทีมสำรองที่ยังไม่ถูกเรียกนับไหม) | |
| ระบบพิช | F40 | `pitch_slots`, `pitch_config`, `my_room()` | สุ่มห้อง, คำนวณเวลา, `next_team` / `skip_team`, view คิว | ก่อน 3 เม.ย. | |
| อาหารที่แพ้ | F19, F23 | `members.food_allergy` | view ให้ Admin ดึงง่าย | ไม่ระบุ | |
| ฝั่ง tech lead | F35, F5 | - | แก้สเปก F35 เป็นลิงก์, Privacy Policy, DNS, URL เว็บจริง | - | |
 