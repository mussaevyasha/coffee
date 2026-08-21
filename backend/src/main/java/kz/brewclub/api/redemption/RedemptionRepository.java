package kz.brewclub.api.redemption;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public interface RedemptionRepository extends JpaRepository<Redemption, UUID> {

    boolean existsByQrJti(String qrJti);

    long countByUserIdAndStatusAndConfirmedAtGreaterThanEqualAndConfirmedAtLessThan(
            UUID userId, RedemptionStatus status, Instant from, Instant to);

    List<Redemption> findByCafeIdAndCreatedAtGreaterThanEqualAndCreatedAtLessThanOrderByCreatedAtDesc(
            Long cafeId, Instant from, Instant to);

    Page<Redemption> findByUserIdAndStatusOrderByConfirmedAtDesc(UUID userId, RedemptionStatus status, Pageable pageable);

    List<Redemption> findByUserIdAndStatus(UUID userId, RedemptionStatus status);

    @Query("select count(distinct r.cafe.id) from Redemption r where r.user.id = :userId and r.status = :status")
    long countDistinctCafes(@Param("userId") UUID userId, @Param("status") RedemptionStatus status);
}
