package com.inu.jeongbobada.domain.course.service;

import com.inu.jeongbobada.domain.course.dto.response.PopularCourseResDto;
import com.inu.jeongbobada.domain.course.repository.CourseOfferingRepository;
import com.inu.jeongbobada.domain.courseReview.service.CourseReviewsChanged;
import java.time.Duration;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.event.TransactionalEventListener;

@Service
@RequiredArgsConstructor
public class PopularCourseService {
    private static final int CARD_COUNT = 4;
    private static final long TTL_NANOS = Duration.ofHours(1).toNanos();
    private final CourseOfferingRepository offerings;
    private List<PopularCourseResDto> cards;
    private long loadedAt;

    // limit이 달라도 같은 순위의 앞부분을 사용한다.
    public synchronized List<PopularCourseResDto> getPopularCourses(int limit) {
        if (cards == null || System.nanoTime() - loadedAt >= TTL_NANOS) {
            cards = List.copyOf(offerings.findPopularCourses(PageRequest.of(0, CARD_COUNT)));
            loadedAt = System.nanoTime();
        }
        return cards.subList(0, Math.min(limit, cards.size()));
    }

    @TransactionalEventListener
    public synchronized void invalidate(CourseReviewsChanged event) {
        cards = null;
    }
}
