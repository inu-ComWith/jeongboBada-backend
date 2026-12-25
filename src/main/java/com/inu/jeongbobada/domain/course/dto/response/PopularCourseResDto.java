package com.inu.jeongbobada.domain.course.dto.response;

import com.inu.jeongbobada.domain.course.enums.CourseType;
import com.inu.jeongbobada.domain.course.enums.Credits;

public record PopularCourseResDto(
    Long courseId, Long professorId, String courseName,
    Credits credits, CourseType courseType, Double averageRating
) {}
