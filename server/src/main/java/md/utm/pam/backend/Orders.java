// Orders: заказы MediShop — копия шаблона Notes.java с другими полями.
// Заказ принадлежит пользователю (user_id из token-а): чужой заказ отвечает
// 404, а не 403 — «не моё» и «не существует» выглядят одинаково.
//
// GET /orders?page=&limit=&search=  -> {items, page, limit, total}
// POST /orders, GET/PUT/DELETE /orders/{id}

package md.utm.pam.backend;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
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
@RequestMapping("/orders")
public class Orders {

	private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd.MM.yyyy");

	private final Db db;

	Orders(Db db) {
		this.db = db;
	}

	private static Map<String, Object> toJson(Map<String, Object> row) {
		return Map.of(
				"id", row.get("id"),
				"date", row.get("date"),
				"pharmacy", row.get("pharmacy"),
				"status", row.get("status"),
				"itemsSummary", row.get("items_summary"),
				"total", ((Number) row.get("total")).doubleValue(),
				"phone", row.get("phone"),
				"comment", row.get("comment"),
				"createdAt", row.get("created_at"));
	}

	/** Ищет заказ только среди заказов текущего пользователя. */
	private Map<String, Object> find(long userId, long id) {
		var rows = db.jdbc.queryForList(
				"SELECT * FROM orders WHERE id = ? AND user_id = ?", id, userId);
		if (rows.isEmpty()) throw Errors.notFound("Order not found");
		return rows.get(0);
	}

	/** GET /orders — мои заказы, новые сверху; search — по составу и аптеке. */
	@GetMapping
	public Map<String, Object> list(@RequestAttribute("userId") long userId,
			@RequestParam(defaultValue = "") String page,
			@RequestParam(defaultValue = "") String limit,
			@RequestParam(defaultValue = "") String search) {
		int pageN = Math.max(parseIntOr(page, 1), 1);
		int limitN = Math.min(Math.max(parseIntOr(limit, 20), 1), 100);

		String where = "user_id = ? AND (items_summary LIKE ? OR pharmacy LIKE ?)";
		String like = "%" + search + "%";

		int total = db.jdbc.queryForObject(
				"SELECT COUNT(*) FROM orders WHERE " + where,
				Integer.class, userId, like, like);
		List<Map<String, Object>> rows = db.jdbc.queryForList(
				"SELECT * FROM orders WHERE " + where
						+ " ORDER BY id DESC LIMIT ? OFFSET ?",
				userId, like, like, limitN, (pageN - 1) * limitN);

		return Map.of(
				"items", rows.stream().map(Orders::toJson).toList(),
				"page", pageN,
				"limit", limitN,
				"total", total);
	}

	/** POST /orders {pharmacy, phone, itemsSummary, total, comment} -> 201 */
	@PostMapping
	@ResponseStatus(HttpStatus.CREATED)
	public Map<String, Object> create(@RequestAttribute("userId") long userId,
			@RequestBody Map<String, Object> body) {
		var o = validate(body);
		// дату и статус нового заказа ставит сервер
		String date = LocalDate.now().format(DATE);
		long id = db.insert(
				"INSERT INTO orders (user_id, date, pharmacy, status, items_summary, "
						+ "total, phone, comment, created_at) "
						+ "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
				userId, date, o.pharmacy(), "Принят", o.itemsSummary(), o.total(),
				o.phone(), o.comment(), Db.nowIso());
		return toJson(find(userId, id));
	}

	/** GET /orders/{id} -> 200 | 404 */
	@GetMapping("/{id}")
	public Map<String, Object> get(@RequestAttribute("userId") long userId,
			@PathVariable long id) {
		return toJson(find(userId, id));
	}

	/** PUT /orders/{id} -> 200 | 404. status можно передать (например «Отменён»). */
	@PutMapping("/{id}")
	public Map<String, Object> update(@RequestAttribute("userId") long userId,
			@PathVariable long id, @RequestBody Map<String, Object> body) {
		var current = find(userId, id);
		var o = validate(body);
		String status = Errors.stringField(body, "status");
		if (status == null) status = (String) current.get("status");
		db.jdbc.update("UPDATE orders SET pharmacy = ?, status = ?, items_summary = ?, "
				+ "total = ?, phone = ?, comment = ? WHERE id = ?",
				o.pharmacy(), status, o.itemsSummary(), o.total(), o.phone(),
				o.comment(), id);
		return toJson(find(userId, id));
	}

	/** DELETE /orders/{id} -> 204 | 404 */
	@DeleteMapping("/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	public void delete(@RequestAttribute("userId") long userId,
			@PathVariable long id) {
		find(userId, id);
		db.jdbc.update("DELETE FROM orders WHERE id = ?", id);
	}

	// ---------------------------------------------------------------------

	private record Input(String pharmacy, String phone, String itemsSummary,
			double total, String comment) {
	}

	/** pharmacy и phone обязательны, total — число >= 0; иначе 400. */
	private static Input validate(Map<String, Object> body) {
		String pharmacy = Errors.stringField(body, "pharmacy");
		if (pharmacy == null) throw Errors.validation("pharmacy is required");
		String phone = Errors.stringField(body, "phone");
		if (phone == null) throw Errors.validation("phone is required");
		double total = 0;
		if (body.get("total") instanceof Number n) total = n.doubleValue();
		if (total < 0) throw Errors.validation("total must be >= 0");
		String items = body.get("itemsSummary") instanceof String s ? s : "";
		String comment = body.get("comment") instanceof String s ? s : "";
		return new Input(pharmacy, phone, items, total, comment);
	}

	private static int parseIntOr(String value, int fallback) {
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {
			return fallback;
		}
	}
}
