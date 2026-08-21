package kz.brewclub.api.cafe;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalTime;

@Embeddable
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class CafeHour {

    /** 1–7, ISO (Monday = 1). */
    @Column(nullable = false)
    private int dayOfWeek;

    private LocalTime opensAt;

    private LocalTime closesAt;

    @Column(name = "is_closed", nullable = false)
    private boolean closed;
}
