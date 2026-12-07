// Admin: админ-панель MediShop (L6). Админ — пользователь с e-mail
// ADMIN_EMAIL; аккаунт создаётся сам при первом запуске сервера.
//
// GET  /admin/orders?status=       -> все заказы всех пользователей
// PUT  /admin/orders/{id}/status   {status} -> заказ с новым статусом
// GET  /admin/stats                -> сводка для панели
// Не админ получает 403 FORBIDDEN.

package md.utm.pam.backend;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/admin")
public class Admin {

	static final String ADMIN_EMAIL = "admin@medishop.md";
	private static final String ADMIN_PASSWORD = "admin123"; // лабораторный

	/** Допустимые статусы — те же, что рисует StatusBadge в приложении. */
	static final Set<String> STATUSES =
			Set.of("Принят", "Готов к выдаче", "Выдан", "Отменён");

	private final Db db;

	Admin(Db db) {
		this.db = db;
		var rows = db.jdbc.queryForList("SELECT id FROM users WHERE email = ?", ADMIN_EMAIL);
		if (rows.isEmpty()) {
			db.insert("INSERT INTO users (email, password_hash, name, created_at) "
					+ "VALUES (?, ?, ?, ?)",
					ADMIN_EMAIL, Auth.hashPassword(ADMIN_PASSWORD),
					"Администратор", Db.nowIso());
		}
	}

	static boolean isAdmin(Db db, long userId) {
		var rows = db.jdbc.queryForList("SELECT email FROM users WHERE id = ?", userId);
		return !rows.isEmpty() && ADMIN_EMAIL.equals(rows.get(0).get("email"));
	}

	private void requireAdmin(long userId) {
		if (!isAdmin(db, userId)) throw Errors.forbidden();
	}

	private static Map<String, Object> toJson(Map<String, Object> row) {
		var m = new LinkedHashMap<String, Object>();
		m.put("id", row.get("id"));
		m.put("date", row.get("date"));
		m.put("pharmacy", row.get("pharmacy"));
		m.put("status", row.get("status"));
		m.put("itemsSummary", row.get("items_summary"));
		m.put("total", ((Number) row.get("total")).doubleValue());
		m.put("phone", row.get("phone"));
		m.put("comment", row.get("comment"));
		m.put("customerName", row.get("customer_name"));
		m.put("customerEmail", row.get("customer_email"));
		return m;
	}

	private static final String SELECT = "SELECT o.*, u.name AS customer_name, "
			+ "u.email AS customer_email FROM orders o JOIN users u ON u.id = o.user_id";

	/** GET /admin/orders?status=Принят — все заказы, новые сверху. */
	@GetMapping("/orders")
	public Map<String, Object> orders(@RequestAttribute("userId") long userId,
			@RequestParam(defaultValue = "") String status) {
		requireAdmin(userId);
		List<Map<String, Object>> rows = status.isEmpty()
				? db.jdbc.queryForList(SELECT + " ORDER BY o.id DESC")
				: db.jdbc.queryForList(SELECT + " WHERE o.status = ? ORDER BY o.id DESC", status);
		return Map.of("items", rows.stream().map(Admin::toJson).toList(),
				"total", rows.size());
	}

	/** PUT /admin/orders/{id}/status {status} -> 200 | 400 | 404 */
	@PutMapping("/orders/{id}/status")
	public Map<String, Object> setStatus(@RequestAttribute("userId") long userId,
			@PathVariable long id, @RequestBody Map<String, Object> body) {
		requireAdmin(userId);
		String status = Errors.stringField(body, "status");
		if (status == null || !STATUSES.contains(status)) {
			throw Errors.validation("status must be one of " + STATUSES);
		}
		int changed = db.jdbc.update("UPDATE orders SET status = ? WHERE id = ?", status, id);
		if (changed == 0) throw Errors.notFound("Order not found");
		return toJson(db.jdbc.queryForList(SELECT + " WHERE o.id = ?", id).get(0));
	}

	/** GET /admin/stats -> сводка: заказы по статусам, выручка, товары. */
	@GetMapping("/stats")
	public Map<String, Object> stats(@RequestAttribute("userId") long userId) {
		requireAdmin(userId);
		var byStatus = new LinkedHashMap<String, Object>();
		for (String s : List.of("Принят", "Готов к выдаче", "Выдан", "Отменён")) {
			byStatus.put(s, db.jdbc.queryForObject(
					"SELECT COUNT(*) FROM orders WHERE status = ?", Integer.class, s));
		}
		Double revenue = db.jdbc.queryForObject(
				"SELECT COALESCE(SUM(total), 0) FROM orders WHERE status <> 'Отменён'",
				Double.class);
		var m = new LinkedHashMap<String, Object>();
		m.put("users", db.jdbc.queryForObject(
				"SELECT COUNT(*) FROM users WHERE email <> ?", Integer.class, ADMIN_EMAIL));
		m.put("orders", db.jdbc.queryForObject("SELECT COUNT(*) FROM orders", Integer.class));
		m.put("revenue", revenue);
		m.put("byStatus", byStatus);
		m.put("products", db.jdbc.queryForObject("SELECT COUNT(*) FROM products", Integer.class));
		m.put("outOfStock", db.jdbc.queryForObject(
				"SELECT COUNT(*) FROM products WHERE in_stock = 0", Integer.class));
		return m;
	}
}
