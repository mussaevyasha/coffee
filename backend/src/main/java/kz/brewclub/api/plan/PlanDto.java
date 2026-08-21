package kz.brewclub.api.plan;

import kz.brewclub.api.common.LocaleUtil;

public record PlanDto(
        String id,
        String name,
        int coffeesPerMonth,
        int priceKzt,
        String badge,
        String badgeRu,
        String badgeKk,
        String colorHex
) {
    public static PlanDto from(Plan plan) {
        return new PlanDto(
                plan.getId(),
                plan.getName(),
                plan.getCoffeesPerMonth(),
                plan.getPriceKzt(),
                plan.getBadgeRu() == null ? null : LocaleUtil.resolve(plan.getBadgeRu(), plan.getBadgeKk()),
                plan.getBadgeRu(),
                plan.getBadgeKk(),
                plan.getColorHex()
        );
    }
}
