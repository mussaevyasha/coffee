package kz.brewclub.api.barista;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import kz.brewclub.api.cafe.Cafe;
import lombok.Getter;
import lombok.Setter;

import java.util.UUID;

@Entity
@Table(name = "baristas")
@Getter
@Setter
public class Barista {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "cafe_id")
    private Cafe cafe;

    @Column(nullable = false, unique = true)
    private String phone;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String passwordHash;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private BaristaRole role = BaristaRole.BARISTA;

    @Column(nullable = false)
    private String locale = "ru";

    @Column(name = "is_active", nullable = false)
    private boolean active = true;
}
