package kz.brewclub.api.cafe;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Embeddable
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class CafeTag {

    @Column(nullable = false)
    private String tagRu;

    @Column(nullable = false)
    private String tagKk;
}
