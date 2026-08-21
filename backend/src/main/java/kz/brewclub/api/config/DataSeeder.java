package kz.brewclub.api.config;

import kz.brewclub.api.barista.Barista;
import kz.brewclub.api.barista.BaristaRepository;
import kz.brewclub.api.barista.BaristaRole;
import kz.brewclub.api.cafe.Cafe;
import kz.brewclub.api.cafe.CafeHour;
import kz.brewclub.api.cafe.CafeRepository;
import kz.brewclub.api.cafe.CafeTag;
import kz.brewclub.api.city.City;
import kz.brewclub.api.city.CityRepository;
import kz.brewclub.api.menu.MenuCategory;
import kz.brewclub.api.menu.MenuItem;
import kz.brewclub.api.menu.MenuItemRepository;
import kz.brewclub.api.plan.Plan;
import kz.brewclub.api.plan.PlanRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalTime;
import java.util.List;

/** Idempotent dev seed: cities, plans, 3 Almaty cafes with hours/tags/menus, demo barista. */
@Component
@RequiredArgsConstructor
@Slf4j
public class DataSeeder implements CommandLineRunner {

    private final CityRepository cityRepository;
    private final PlanRepository planRepository;
    private final CafeRepository cafeRepository;
    private final MenuItemRepository menuItemRepository;
    private final BaristaRepository baristaRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    @Transactional
    public void run(String... args) {
        seedCities();
        seedPlans();
        seedCafesAndMenus();
        seedBarista();
    }

    private void seedCities() {
        if (cityRepository.count() > 0) {
            return;
        }
        record C(String ru, String kk, double lat, double lon) {
        }
        List<C> cities = List.of(
                new C("Алматы", "Алматы", 43.238949, 76.889709),
                new C("Астана", "Астана", 51.169392, 71.449074),
                new C("Шымкент", "Шымкент", 42.341700, 69.590100),
                new C("Атырау", "Атырау", 47.094500, 51.923800),
                new C("Актобе", "Ақтөбе", 50.283900, 57.166000),
                new C("Тараз", "Тараз", 42.900000, 71.366700),
                new C("Семей", "Семей", 50.411100, 80.227500),
                new C("Павлодар", "Павлодар", 52.287100, 76.967400),
                new C("Костанай", "Қостанай", 53.214400, 63.624600),
                new C("Усть-Каменогорск", "Өскемен", 49.948300, 82.627500));
        for (C c : cities) {
            City city = new City();
            city.setNameRu(c.ru());
            city.setNameKk(c.kk());
            city.setLat(c.lat());
            city.setLon(c.lon());
            cityRepository.save(city);
        }
        log.info("Seeded {} cities", cities.size());
    }

    private void seedPlans() {
        if (planRepository.count() > 0) {
            return;
        }
        planRepository.save(plan("base", "Base", 22, 14900, null, null, "#D47C3A", 1));
        planRepository.save(plan("plus", "Plus", 23, 18900, "Популярный", "Танымал", "#7A9E7E", 2));
        planRepository.save(plan("max", "Max", 23, 24900, "VIP", "VIP", "#C4756A", 3));
        log.info("Seeded 3 plans");
    }

    private Plan plan(String id, String name, int coffees, int price, String badgeRu, String badgeKk,
                      String colorHex, int sortOrder) {
        Plan plan = new Plan();
        plan.setId(id);
        plan.setName(name);
        plan.setCoffeesPerMonth(coffees);
        plan.setPriceKzt(price);
        plan.setBadgeRu(badgeRu);
        plan.setBadgeKk(badgeKk);
        plan.setColorHex(colorHex);
        plan.setSortOrder(sortOrder);
        return plan;
    }

    private void seedCafesAndMenus() {
        if (cafeRepository.count() > 0) {
            return;
        }
        City almaty = cityRepository.findByActiveTrueOrderByIdAsc().stream()
                .filter(c -> "Алматы".equals(c.getNameRu()))
                .findFirst()
                .orElseThrow();

        Cafe ritual = cafe(almaty, "Ritual Coffee",
                "Спешелти-кофейня с обжаркой на месте и уютным залом.",
                "Жергілікті қуырылған спешелти кофеханасы, жайлы залы бар.",
                "ул. Абая 14", "Абай көшесі 14",
                43.240200, 76.928600, "+77271112233",
                "https://images.unsplash.com/photo-1554118811-1e0d58224f24",
                List.of(new CafeTag("спешелти", "спешелти"), new CafeTag("завтраки", "таңғы ас"),
                        new CafeTag("wi-fi", "wi-fi")));

        Cafe blackBear = cafe(almaty, "Black Bear",
                "Тёмная обжарка, быстрый сервис и кофе с собой в центре города.",
                "Қара қуыру, жылдам қызмет және қала орталығында кофе өзіңмен бірге.",
                "пр. Достык 5", "Достық даңғылы 5",
                43.256500, 76.955400, "+77272223344",
                "https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb",
                List.of(new CafeTag("кофе с собой", "кофе өзіңмен"), new CafeTag("десерты", "десерттер")));

        Cafe nomad = cafe(almaty, "Nomad Brew",
                "Авторские напитки и альтернативные методы заваривания.",
                "Авторлық сусындар және балама демдеу әдістері.",
                "ул. Панфилова 22", "Панфилов көшесі 22",
                43.261700, 76.942100, "+77273334455",
                "https://images.unsplash.com/photo-1453614512568-c4024d13c247",
                List.of(new CafeTag("альтернатива", "альтернатива"), new CafeTag("атмосферно", "атмосфералы"),
                        new CafeTag("работа с ноутбуком", "ноутбукпен жұмыс")));

        for (Cafe cafe : List.of(ritual, blackBear, nomad)) {
            seedMenu(cafe);
        }
        log.info("Seeded 3 Almaty cafes with hours, tags and menus");
    }

    private Cafe cafe(City city, String name, String descRu, String descKk, String addrRu, String addrKk,
                      double lat, double lon, String phone, String photoUrl, List<CafeTag> tags) {
        Cafe cafe = new Cafe();
        cafe.setCity(city);
        cafe.setName(name);
        cafe.setDescriptionRu(descRu);
        cafe.setDescriptionKk(descKk);
        cafe.setAddressRu(addrRu);
        cafe.setAddressKk(addrKk);
        cafe.setLat(lat);
        cafe.setLon(lon);
        cafe.setPhone(phone);
        cafe.setPhotoUrl(photoUrl);
        cafe.getTags().addAll(tags);
        // Mon–Fri 07:00–22:00, Sat–Sun 09:00–20:00
        for (int day = 1; day <= 5; day++) {
            cafe.getHours().add(new CafeHour(day, LocalTime.of(7, 0), LocalTime.of(22, 0), false));
        }
        cafe.getHours().add(new CafeHour(6, LocalTime.of(9, 0), LocalTime.of(20, 0), false));
        cafe.getHours().add(new CafeHour(7, LocalTime.of(9, 0), LocalTime.of(20, 0), false));
        return cafeRepository.save(cafe);
    }

    private void seedMenu(Cafe cafe) {
        record M(String ru, String kk, MenuCategory cat, Integer volume, int extra) {
        }
        List<M> items = List.of(
                new M("Эспрессо", "Эспрессо", MenuCategory.COFFEE, 60, 0),
                new M("Американо", "Американо", MenuCategory.COFFEE, 250, 0),
                new M("Капучино", "Капучино", MenuCategory.COFFEE, 300, 0),
                new M("Латте", "Латте", MenuCategory.COFFEE, 300, 0),
                new M("Флэт уайт", "Флэт уайт", MenuCategory.COFFEE, 250, 0),
                new M("Раф", "Раф", MenuCategory.COFFEE, 300, 200),
                new M("Какао", "Какао", MenuCategory.OTHER, 300, 0));
        int sort = 0;
        for (M m : items) {
            MenuItem item = new MenuItem();
            item.setCafe(cafe);
            item.setNameRu(m.ru());
            item.setNameKk(m.kk());
            item.setCategory(m.cat());
            item.setVolumeMl(m.volume());
            item.setExtraCharge(m.extra());
            item.setSortOrder(sort++);
            menuItemRepository.save(item);
        }
    }

    private void seedBarista() {
        if (baristaRepository.count() > 0) {
            return;
        }
        Cafe firstCafe = cafeRepository.findByActiveTrue().stream()
                .min((a, b) -> Long.compare(a.getId(), b.getId()))
                .orElseThrow();
        Barista barista = new Barista();
        barista.setCafe(firstCafe);
        barista.setPhone("+77770000001");
        barista.setName("Демо Бариста");
        barista.setPasswordHash(passwordEncoder.encode("demo1234"));
        barista.setRole(BaristaRole.OWNER);
        baristaRepository.save(barista);
        log.info("Seeded demo barista +77770000001 (OWNER of {})", firstCafe.getName());
    }
}
