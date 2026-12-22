-- 기존 6종 출결 방식을 사용 중인 DB 전용. 기타로 합친 원래 값은 백업 없이 복원할 수 없다.
BEGIN;

ALTER TABLE course_review DROP CONSTRAINT IF EXISTS course_review_attendance_check;

UPDATE course_review SET attendance = 'OTHER'
WHERE attendance IN ('ASSIGNMENT_OR_QUIZ', 'ONLINE_RECORD', 'MULTIPLE');

ALTER TABLE course_review ADD CONSTRAINT course_review_attendance_check
    CHECK (attendance IN ('NONE', 'ELECTRONIC', 'ROLL_CALL', 'OTHER'));

COMMIT;
