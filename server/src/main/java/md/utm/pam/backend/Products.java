// Products: каталог аптеки MediShop. Сделано по образцу Notes.java,
// но товары ОБЩИЕ для всех пользователей (в таблице нет user_id):
// каталог один, видит его любой вошедший.
//
// GET /products?page=&limit=&search=  -> {items, page, limit, total}
// POST /products, GET/PUT/DELETE /products/{id}

package md.utm.pam.backend;

import java.util.List;
import java.util.Locale;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/products")
public class Products {

	private static final Locale RU = Locale.forLanguageTag("ru");

	private final Db db;

	// Читать каталог может любой вошедший, менять — только админ (403).
	private void requireAdmin(long userId) {
		if (!Admin.isAdmin(db, userId)) throw Errors.forbidden();
	}

	Products(Db db) {
		this.db = db;
		seed(); // пустой каталог при первом запуске наполняется сам
	}

	/** Строка базы -> JSON контракта (camelCase, как у notes). */
	private static Map<String, Object> toJson(Map<String, Object> row) {
		return Map.of(
				"id", row.get("id"),
				"name", row.get("name"),
				"description", row.get("description"),
				"price", ((Number) row.get("price")).doubleValue(),
				"category", row.get("category"),
				"inStock", ((Number) row.get("in_stock")).intValue() == 1,
				"createdAt", row.get("created_at"));
	}

	private Map<String, Object> find(long id) {
		var rows = db.jdbc.queryForList("SELECT * FROM products WHERE id = ?", id);
		if (rows.isEmpty()) throw Errors.notFound("Product not found");
		return rows.get(0);
	}

	/** GET /products?page=1&limit=20&search= -> пагинированный конверт */
	@GetMapping
	public Map<String, Object> list(
			@RequestParam(defaultValue = "") String page,
			@RequestParam(defaultValue = "") String limit,
			@RequestParam(defaultValue = "") String search) {
		int pageN = Math.max(parseIntOr(page, 1), 1);
		int limitN = Math.min(Math.max(parseIntOr(limit, 20), 1), 100);

		// поиск по названию и категории, без учёта регистра (и для кириллицы)
		String like = "%" + search.trim().toLowerCase(RU) + "%";
		String where = "name_lc LIKE ? OR lower(category) LIKE ?";

		int total = db.jdbc.queryForObject(
				"SELECT COUNT(*) FROM products WHERE " + where,
				Integer.class, like, like);
		List<Map<String, Object>> rows = db.jdbc.queryForList(
				"SELECT * FROM products WHERE " + where
						+ " ORDER BY id LIMIT ? OFFSET ?",
				like, like, limitN, (pageN - 1) * limitN);

		return Map.of(
				"items", rows.stream().map(Products::toJson).toList(),
				"page", pageN,
				"limit", limitN,
				"total", total);
	}

	/** GET /products/{id} -> 200 | 404 */
	@GetMapping("/{id}")
	public Map<String, Object> get(@PathVariable long id) {
		return toJson(find(id));
	}

	/** POST /products {name, description, price, category, inStock} -> 201 */
	@PostMapping
	@ResponseStatus(HttpStatus.CREATED)
	public Map<String, Object> create(@RequestAttribute("userId") long userId,
			@RequestBody Map<String, Object> body) {
		requireAdmin(userId);
		var p = validate(body);
		long id = insert(p.name(), p.description(), p.price(), p.category(), p.inStock());
		return toJson(find(id));
	}

	/** PUT /products/{id} -> 200 | 404 */
	@PutMapping("/{id}")
	public Map<String, Object> update(@RequestAttribute("userId") long userId,
			@PathVariable long id, @RequestBody Map<String, Object> body) {
		requireAdmin(userId);
		find(id); // 404 раньше всего остального
		var p = validate(body);
		db.jdbc.update("UPDATE products SET name = ?, name_lc = ?, description = ?, "
				+ "price = ?, category = ?, in_stock = ? WHERE id = ?",
				p.name(), p.name().toLowerCase(RU), p.description(), p.price(),
				p.category(), p.inStock() ? 1 : 0, id);
		return toJson(find(id));
	}

	/** DELETE /products/{id} -> 204 | 404 */
	@DeleteMapping("/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	public void delete(@RequestAttribute("userId") long userId,
			@PathVariable long id) {
		requireAdmin(userId);
		find(id);
		db.jdbc.update("DELETE FROM products WHERE id = ?", id);
	}

	// ---------------------------------------------------------------------

	private record Input(String name, String description, double price,
			String category, boolean inStock) {
	}

	/** Проверка тела: name обязателен, price — число >= 0, иначе 400. */
	private static Input validate(Map<String, Object> body) {
		String name = Errors.stringField(body, "name");
		if (name == null) throw Errors.validation("name is required");
		if (!(body.get("price") instanceof Number price) || price.doubleValue() < 0) {
			throw Errors.validation("price must be a number >= 0");
		}
		String description = body.get("description") instanceof String s ? s : "";
		String category = body.get("category") instanceof String s ? s : "";
		boolean inStock = !(body.get("inStock") instanceof Boolean b) || b;
		return new Input(name, description, price.doubleValue(), category, inStock);
	}

	private long insert(String name, String description, double price,
			String category, boolean inStock) {
		return db.insert("INSERT INTO products (name, name_lc, description, price, "
				+ "category, in_stock, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)",
				name, name.toLowerCase(RU), description, price, category,
				inStock ? 1 : 0, Db.nowIso());
	}

	private static int parseIntOr(String value, int fallback) {
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {
			return fallback;
		}
	}

	// ---------------------------------------------------------------------
	// Seed: 26 товаров — больше одной страницы (limit 20), чтобы на защите
	// было видно пагинацию. Только если таблица пустая: повторный запуск
	// ничего не дублирует.
	// ---------------------------------------------------------------------

	private void seed() {
		Integer count = db.jdbc.queryForObject("SELECT COUNT(*) FROM products", Integer.class);
		if (count != null && count > 0) return;
		Object[][] seed = {
			{"Парацетамол 500 мг, 10 таблеток", "Жаропонижающее и обезболивающее средство. Применяется при повышенной температуре, головной и зубной боли. Принимать после еды, запивая водой.", 18.50, "Обезболивающие", true},
			{"Ибупрофен 200 мг, 20 таблеток, покрытых оболочкой", "Нестероидное противовоспалительное средство. Снижает температуру, уменьшает боль и воспаление. Не рекомендуется принимать натощак.", 32.00, "Обезболивающие", true},
			{"Аспирин Кардио 100 мг, 28 таблеток", "Ацетилсалициловая кислота в кишечнорастворимой оболочке. Применяется по назначению врача для профилактики тромбообразования.", 74.90, "Обезболивающие", true},
			{"Нафтизин 0,1% капли назальные, 10 мл", "Сосудосуживающие капли при насморке и заложенности носа. Не применять дольше 5–7 дней подряд.", 21.40, "Простуда и грипп", true},
			{"Терафлю Экстра порошок, 10 пакетиков", "Комбинированное средство при простуде и гриппе: снижает температуру, облегчает боль в горле и заложенность носа.", 142.00, "Простуда и грипп", false},
			{"Активированный уголь 250 мг, 20 таблеток", "Энтеросорбент. Помогает при пищевых отравлениях, вздутии и диарее. Принимать отдельно от других лекарств.", 12.80, "Желудок", true},
			{"Смекта порошок для суспензии, 10 пакетиков", "Противодиарейное средство природного происхождения. Содержимое пакетика разводят в половине стакана воды.", 98.60, "Желудок", true},
			{"Витамин C 1000 мг, 30 шипучих таблеток", "Источник витамина C для поддержки иммунитета. Таблетку растворяют в стакане воды.", 87.00, "Витамины", true},
			{"Магний B6, 50 таблеток", "Комплекс магния и витамина B6. Применяется при повышенной утомляемости и нагрузках.", 118.50, "Витамины", true},
			{"Супрастин 25 мг, 20 таблеток", "Антигистаминное средство при аллергическом рините, крапивнице и кожном зуде. Может вызывать сонливость.", 56.30, "Аллергия", true},
			{"Пантенол спрей 130 г", "Средство для ухода за кожей после ожогов и раздражений. Наносить на очищенную поверхность 1–2 раза в день.", 165.00, "Антисептики", true},
			{"Перекись водорода 3%, 100 мл", "Антисептик для обработки ран и ссадин. Только для наружного применения.", 8.90, "Антисептики", true},
			{"Нурофен Экспресс 200 мг, 16 капсул", "Быстродействующий ибупрофен в жидких капсулах при головной, зубной и мышечной боли.", 64.70, "Обезболивающие", true},
			{"Но-шпа 40 мг, 24 таблетки", "Спазмолитик при спазмах желудка, кишечника и при болезненных менструациях.", 59.90, "Обезболивающие", true},
			{"Колдрекс порошок с лимоном, 10 пакетиков", "Горячий напиток при первых симптомах простуды: снимает жар, головную боль и ломоту.", 96.40, "Простуда и грипп", true},
			{"Стрепсилс леденцы с мёдом и лимоном, 24 шт.", "Антисептические леденцы при боли в горле. Рассасывать по одному каждые 2–3 часа.", 72.00, "Простуда и грипп", true},
			{"Аквамарис спрей назальный, 30 мл", "Раствор морской воды для промывания носа. Подходит для ежедневной гигиены.", 89.50, "Простуда и грипп", true},
			{"Мезим форте 20 таблеток", "Ферментный препарат: помогает пищеварению при переедании и тяжести в желудке.", 47.30, "Желудок", true},
			{"Гевискон суспензия, 150 мл", "Средство от изжоги: образует защитный слой над содержимым желудка.", 134.00, "Желудок", false},
			{"Линекс 16 капсул", "Пробиотик для восстановления микрофлоры кишечника, в том числе после антибиотиков.", 152.80, "Желудок", true},
			{"Омега-3 1000 мг, 60 капсул", "Рыбий жир с жирными кислотами Омега-3 для сердца и сосудов.", 189.00, "Витамины", true},
			{"Витамин D3 2000 МЕ, 60 таблеток", "Витамин D для костей и иммунитета, особенно в осенне-зимний период.", 76.50, "Витамины", true},
			{"Компливит 30 таблеток", "Комплекс 11 витаминов и 8 минералов на каждый день.", 68.20, "Витамины", true},
			{"Лоратадин 10 мг, 10 таблеток", "Антигистаминное средство без выраженного снотворного эффекта.", 24.60, "Аллергия", true},
			{"Хлоргексидин 0,05%, 100 мл", "Антисептический раствор для обработки кожи, ран и полоскания.", 11.90, "Антисептики", true},
			{"Бепантен мазь 5%, 30 г", "Заживляющая мазь при трещинах, ссадинах и раздражении кожи.", 128.40, "Антисептики", true},
		};
		for (Object[] p : seed) {
			insert((String) p[0], (String) p[1], (Double) p[2], (String) p[3], (Boolean) p[4]);
		}
	}
}
