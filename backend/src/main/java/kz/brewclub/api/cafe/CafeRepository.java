package kz.brewclub.api.cafe;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CafeRepository extends JpaRepository<Cafe, Long> {

    List<Cafe> findByActiveTrue();

    List<Cafe> findByCityIdAndActiveTrue(Long cityId);

    long countByActiveTrue();
}
