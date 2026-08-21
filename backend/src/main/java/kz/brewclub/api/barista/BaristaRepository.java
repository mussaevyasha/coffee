package kz.brewclub.api.barista;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface BaristaRepository extends JpaRepository<Barista, UUID> {

    Optional<Barista> findByPhoneAndActiveTrue(String phone);

    Optional<Barista> findByIdAndActiveTrue(UUID id);
}
