package kz.brewclub.api.cafe;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ReviewRepository extends JpaRepository<Review, Long> {

    Optional<Review> findByCafeIdAndUserId(Long cafeId, UUID userId);

    List<Review> findByCafeIdOrderByCreatedAtDesc(Long cafeId);

    List<Review> findByCafeId(Long cafeId);
}
