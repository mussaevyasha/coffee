package kz.brewclub.api.menu;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MenuItemRepository extends JpaRepository<MenuItem, Long> {

    List<MenuItem> findByCafeIdOrderBySortOrderAscIdAsc(Long cafeId);

    List<MenuItem> findByCafeIdAndAvailableTrueOrderBySortOrderAscIdAsc(Long cafeId);
}
