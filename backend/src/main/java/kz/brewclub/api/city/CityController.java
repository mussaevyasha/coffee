package kz.brewclub.api.city;

import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.ErrorCode;
import kz.brewclub.api.common.GeoUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Comparator;
import java.util.List;

@RestController
@RequestMapping("/cities")
@RequiredArgsConstructor
public class CityController {

    private final CityRepository cityRepository;

    @GetMapping
    public List<CityDto> list() {
        return cityRepository.findByActiveTrueOrderByIdAsc().stream().map(CityDto::from).toList();
    }

    @GetMapping("/resolve")
    public CityDto resolve(@RequestParam double lat, @RequestParam double lon) {
        return cityRepository.findByActiveTrueOrderByIdAsc().stream()
                .min(Comparator.comparingDouble(c -> GeoUtil.distanceKm(lat, lon, c.getLat(), c.getLon())))
                .map(CityDto::from)
                .orElseThrow(() -> new ApiException(ErrorCode.CITY_NOT_FOUND));
    }
}
