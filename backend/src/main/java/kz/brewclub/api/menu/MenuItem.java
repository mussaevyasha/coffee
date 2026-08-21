package kz.brewclub.api.menu;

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

@Entity
@Table(name = "menu_items")
@Getter
@Setter
public class MenuItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "cafe_id")
    private Cafe cafe;

    @Column(nullable = false)
    private String nameRu;

    @Column(nullable = false)
    private String nameKk;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private MenuCategory category = MenuCategory.COFFEE;

    private Integer volumeMl;

    @Column(name = "is_available", nullable = false)
    private boolean available = true;

    @Column(nullable = false)
    private int sortOrder = 0;

    @Column(nullable = false)
    private boolean includedInSubscription = true;

    /** Extra charge in tenge for premium drinks, 0 = fully covered by subscription. */
    @Column(nullable = false)
    private int extraCharge = 0;
}
