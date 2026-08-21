package kz.brewclub.api.plan;

import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/plans")
@RequiredArgsConstructor
public class PlanController {

    private final PlanRepository planRepository;

    @GetMapping
    public List<PlanDto> list() {
        return planRepository.findByActiveTrueOrderBySortOrderAsc().stream().map(PlanDto::from).toList();
    }
}
