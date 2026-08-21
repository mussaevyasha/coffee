package kz.brewclub.api.cafe;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;
import kz.brewclub.api.city.City;
import lombok.Getter;
import lombok.Setter;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "cafes")
@Getter
@Setter
public class Cafe {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "city_id")
    private City city;

    @Column(nullable = false)
    private String name;

    @Column(length = 2000)
    private String descriptionRu;

    @Column(length = 2000)
    private String descriptionKk;

    private String addressRu;

    private String addressKk;

    private double lat;

    private double lon;

    private String phone;

    private String photoUrl;

    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    @Column(nullable = false)
    private double ratingAvg = 0;

    @Column(nullable = false)
    private int ratingCount = 0;

    @ElementCollection(fetch = FetchType.LAZY)
    @CollectionTable(name = "cafe_hours", joinColumns = @JoinColumn(name = "cafe_id"))
    @OrderBy("dayOfWeek ASC")
    private List<CafeHour> hours = new ArrayList<>();

    @ElementCollection(fetch = FetchType.LAZY)
    @CollectionTable(name = "cafe_tags", joinColumns = @JoinColumn(name = "cafe_id"))
    private List<CafeTag> tags = new ArrayList<>();
}
