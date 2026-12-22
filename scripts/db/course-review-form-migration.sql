BEGIN;

-- 기존 후기에는 수강 연도·학기가 없어서 서버가 임의로 정할 수 없다.
-- 후기가 있는 DB는 이 스크립트 대신 기존 값을 보존하는 별도 이관 절차가 필요하다.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM course_review) THEN
        RAISE EXCEPTION 'course_review에 기존 데이터가 있습니다. 후기 보존을 위한 별도 이관이 필요합니다.';
    END IF;
END
$$;

-- Hibernate의 스키마 갱신으로는 기존 Enum의 CHECK 목록이 바뀌지 않는다.
ALTER TABLE course_review
    DROP CONSTRAINT IF EXISTS course_review_attendance_check,
    DROP CONSTRAINT IF EXISTS course_review_exam_count_check,
    DROP CONSTRAINT IF EXISTS course_review_group_activity_check,
    DROP CONSTRAINT IF EXISTS course_review_academic_year_check,
    DROP CONSTRAINT IF EXISTS course_review_semester_check;

ALTER TABLE course_review
    ADD COLUMN IF NOT EXISTS academic_year VARCHAR(255),
    ADD COLUMN IF NOT EXISTS semester VARCHAR(255),
    ADD COLUMN IF NOT EXISTS assignment_frequency VARCHAR(255),
    ADD COLUMN IF NOT EXISTS quiz_frequency VARCHAR(255);

ALTER TABLE course_review
    ALTER COLUMN academic_year TYPE VARCHAR(255) USING academic_year::VARCHAR,
    ALTER COLUMN academic_year SET NOT NULL,
    ALTER COLUMN semester SET NOT NULL,
    ALTER COLUMN assignment_frequency SET NOT NULL,
    ALTER COLUMN quiz_frequency SET NOT NULL,
    ALTER COLUMN content TYPE VARCHAR(1000);

ALTER TABLE course_review
    ADD CONSTRAINT course_review_attendance_check
        CHECK (attendance IN ('NONE', 'ELECTRONIC', 'ROLL_CALL', 'ASSIGNMENT_OR_QUIZ', 'ONLINE_RECORD', 'MULTIPLE')),
    ADD CONSTRAINT course_review_exam_count_check
        CHECK (exam_count IN ('ZERO', 'ONE', 'TWO', 'THREE_OR_MORE')),
    ADD CONSTRAINT course_review_group_activity_check
        CHECK (group_activity IN ('NONE', 'SOMETIMES', 'ALWAYS')),
    ADD CONSTRAINT course_review_academic_year_check
        CHECK (academic_year IN ('YEAR_2023', 'YEAR_2024', 'YEAR_2025', 'YEAR_2026', 'YEAR_2027')),
    ADD CONSTRAINT course_review_semester_check
        CHECK (semester IN ('FIRST', 'SUMMER', 'SECOND', 'WINTER'));

ALTER TABLE course_offering
    DROP CONSTRAINT IF EXISTS course_offering_semester_check,
    ADD CONSTRAINT course_offering_semester_check
        CHECK (semester IN ('FIRST', 'SUMMER', 'SECOND', 'WINTER'));

ALTER TABLE course_review
    DROP CONSTRAINT IF EXISTS uk_user_course_professor_review,
    DROP CONSTRAINT IF EXISTS uk_user_course_professor_term_review;

ALTER TABLE course_review
    ADD CONSTRAINT uk_user_course_professor_review
        UNIQUE (user_id, course_id, professor_id);

ALTER TABLE course_review
    DROP COLUMN IF EXISTS enrollment_grade,
    DROP COLUMN IF EXISTS text_book,
    DROP COLUMN IF EXISTS assignment_difficulty,
    DROP COLUMN IF EXISTS assignment_amount,
    DROP COLUMN IF EXISTS quiz_difficulty,
    DROP COLUMN IF EXISTS exam_difficulty,
    DROP COLUMN IF EXISTS quiz_count;

COMMIT;
