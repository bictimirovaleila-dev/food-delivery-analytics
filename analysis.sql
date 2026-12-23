-- Доставка еды. SQLite, январь–июнь 2026 года.
-- Каждый запрос можно выполнить отдельно. Исходные данные не меняются.

-- ============================================================
-- 1. Знакомство с четырьмя таблицами
-- ============================================================

-- 1. Первые пять строк users
SELECT * FROM users LIMIT 5;

-- 2. Количество пользователей в таблице users
SELECT COUNT(*) FROM users;

-- 3. Первые пять строк orders
SELECT * FROM orders LIMIT 5;

-- 4. Количество строк в orders
SELECT COUNT(*) FROM orders;

-- 5. Первые пять строк products
SELECT * FROM products LIMIT 5;

-- 6. Количество строк в products
SELECT COUNT(*) FROM products;

-- 7. Первые пять строк events
SELECT * FROM events LIMIT 5;

-- 8. Количество записей в журнале событий
SELECT COUNT(*) FROM events;

-- ============================================================
-- 2. Дубли, география, связи и пропуски
-- ============================================================

-- 9. Повторяющиеся идентификаторы пользователей
SELECT user_id, COUNT(*)
FROM users
GROUP BY user_id
HAVING COUNT(*) > 1;

-- 10. Повторяющиеся номера заказов
SELECT order_id, COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 11. Повторяющиеся идентификаторы товаров
SELECT product_id, COUNT(*)
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- 12. Повторяющиеся идентификаторы событий
SELECT event_id, COUNT(*)
FROM events
GROUP BY event_id
HAVING COUNT(*) > 1;

-- 13. Полные дубли событий с одинаковым event_id
SELECT event_id, user_id, event_time, event_name, product_id, order_id, COUNT(*) AS count
FROM events
GROUP BY event_id, user_id, event_time, event_name, product_id, order_id
HAVING COUNT(*) > 1;

-- 14. Список стран
SELECT DISTINCT country FROM users;

-- 15. Количество пользователей по сочетаниям города и страны
SELECT country, city, COUNT(*)
FROM users
GROUP BY country, city
ORDER BY city, country;

-- 16. События с неизвестным товаром
SELECT events.product_id
FROM events
LEFT JOIN products
ON events.product_id = products.product_id
WHERE products.product_id IS NULL
  AND events.product_id IS NOT NULL;

-- 17. События с неизвестным номером заказа
SELECT events.order_id
FROM events
LEFT JOIN orders
ON events.order_id = orders.order_id
WHERE orders.order_id IS NULL
  AND events.order_id IS NOT NULL;

-- 18. События с неизвестным пользователем
SELECT events.user_id
FROM events
LEFT JOIN users
ON events.user_id = users.user_id
WHERE users.user_id IS NULL
  AND events.user_id IS NOT NULL;

-- 19. Заказы без соответствующей записи в users
SELECT orders.order_id, orders.user_id
FROM orders
LEFT JOIN users ON orders.user_id = users.user_id
WHERE users.user_id IS NULL;

-- 20. Пропуски в основных полях users
SELECT COUNT(*) FROM users
WHERE user_id IS NULL
   OR registration_date IS NULL;

-- 21. Пропуски в основных полях events
SELECT COUNT(*) FROM events
WHERE event_id IS NULL
   OR user_id IS NULL
   OR event_time IS NULL
   OR event_name IS NULL;

-- 22. Пропуски в основных полях orders
SELECT COUNT(*) FROM orders
WHERE order_id IS NULL
   OR user_id IS NULL
   OR order_date IS NULL
   OR status IS NULL
   OR subtotal IS NULL
   OR discount IS NULL
   OR total IS NULL;

-- 23. Пропуски в основных полях products
SELECT COUNT(*) FROM products
WHERE product_id IS NULL
   OR product_name IS NULL
   OR price IS NULL;

-- ============================================================
-- 3. Статусы, события и действия отдельных пользователей
-- ============================================================

-- 24. Список статусов заказов
SELECT DISTINCT status FROM orders;

-- 25. Количество заказов по статусам
SELECT status, COUNT(*)
FROM orders
GROUP BY status;

-- 26. Список типов событий
SELECT DISTINCT event_name FROM events;

-- 27. Количество записей каждого типа
SELECT event_name, COUNT(*)
FROM events
GROUP BY event_name;

-- 28. Количество уникальных пользователей по типам событий
SELECT COUNT(DISTINCT user_id), event_name
FROM events
GROUP BY event_name;

-- 29. Пользователи с событием order_completed
SELECT DISTINCT user_id
FROM events
WHERE event_name = 'order_completed';

-- 30. История событий пользователя № 1
SELECT *
FROM events
WHERE user_id = 1
ORDER BY event_time;

-- 31. История событий пользователя № 17
SELECT *
FROM events
WHERE user_id = 17
ORDER BY event_time;

-- 32. История событий пользователя № 43
SELECT *
FROM events
WHERE user_id = 43
ORDER BY event_time;

-- 33. История событий пользователя № 47
SELECT *
FROM events
WHERE user_id = 47
ORDER BY event_time;

-- ============================================================
-- 4. Сверка событий, дат и сумм
-- ============================================================

-- 34. Статусы заказов, для которых есть событие order_completed
SELECT orders.status, COUNT(*)
FROM events
LEFT JOIN orders ON orders.order_id = events.order_id
WHERE events.event_name = 'order_completed'
GROUP BY orders.status;

-- 35. Общее число событий order_completed
SELECT COUNT(event_name) FROM events
WHERE event_name = 'order_completed';

-- 36. Число уникальных заказов с событием order_completed
SELECT COUNT(DISTINCT order_id) FROM events
WHERE event_name = 'order_completed';

-- 37. Заказы с повторными событиями завершения
SELECT COUNT(order_id), order_id
FROM events
WHERE event_name = 'order_completed'
GROUP BY order_id
HAVING COUNT(order_id) > 1;

-- 38. Пользователи с повторными событиями регистрации
SELECT COUNT(user_id), user_id
FROM events
WHERE event_name = 'registration'
GROUP BY user_id
HAVING COUNT(user_id) > 1;

-- 39. События до регистрации
SELECT users.user_id, registration_date, events.event_time, events.event_name
FROM users
LEFT JOIN events ON users.user_id = events.user_id
WHERE events.event_time < registration_date;

-- 40. Заказы с нулевой или отрицательной суммой до или после скидки
SELECT * FROM orders
WHERE total <= 0 OR subtotal <= 0;

-- 41. Пользователи, у которых в журнале есть только регистрация
SELECT user_id, COUNT(DISTINCT event_name)
FROM events
GROUP BY user_id
HAVING COUNT(DISTINCT event_name) = 1 AND MIN(event_name) = 'registration';

-- 42. Количество пользователей только с регистрацией
SELECT COUNT(*)
FROM (
    SELECT user_id, COUNT(DISTINCT event_name)
    FROM events
    GROUP BY user_id
    HAVING COUNT(DISTINCT event_name) = 1 AND MIN(event_name) = 'registration'
);

-- ============================================================
-- 5. Продуктовые метрики
-- ============================================================

-- 43. Зарегистрированные пользователи
SELECT COUNT(DISTINCT user_id) FROM users;

-- 44. Покупатели хотя бы с одним платным доставленным заказом
SELECT COUNT(DISTINCT user_id)
FROM (
    SELECT * FROM orders
    WHERE total > 0 AND status = 'delivered'
);

-- 45. Все заказы
SELECT COUNT(DISTINCT order_id) FROM orders;

-- 46. Доставленные заказы
SELECT COUNT(DISTINCT order_id) FROM orders
WHERE status = 'delivered';

-- 47. Доставленные заказы с нулевой суммой
SELECT COUNT(DISTINCT order_id) FROM orders
WHERE status = 'delivered' AND total = 0;

-- 48. Платные доставленные заказы
SELECT COUNT(DISTINCT order_id) FROM orders
WHERE status = 'delivered' AND total > 0;

-- 49. Конверсия из регистрации в первую платную покупку, %
SELECT
    (SELECT COUNT(DISTINCT user_id) FROM orders
     WHERE status = 'delivered' AND total > 0)
    * 100.0 /
    (SELECT COUNT(user_id) FROM users) AS CR;

-- 50. Доля отменённых заказов, %
SELECT
    (SELECT COUNT(DISTINCT order_id) FROM orders WHERE status = 'cancelled')
    * 100.0 /
    (SELECT COUNT(order_id) FROM orders) AS cancellation_rate;

-- 51. Доля заказов с возвратом, %
SELECT
    (SELECT COUNT(DISTINCT order_id) FROM orders WHERE status = 'refunded')
    * 100.0 /
    (SELECT COUNT(order_id) FROM orders) AS refund_rate;

-- ============================================================
-- 6. Денежные метрики за весь период
-- ============================================================

-- 52. Стоимость доставленных заказов до скидок (GMV)
SELECT SUM(subtotal) FROM orders
WHERE status = 'delivered';

-- 53. Средний чек до скидок по всем доставленным заказам
SELECT AVG(subtotal) FROM orders
WHERE status = 'delivered';

-- 54. Средние расходы на одного зарегистрированного пользователя
SELECT
    (SELECT SUM(total) FROM orders WHERE status = 'delivered')
    /
    (SELECT COUNT(DISTINCT user_id) FROM users);

-- 55. Средние расходы на одного покупателя
SELECT
    (SELECT SUM(total) FROM orders WHERE status = 'delivered')
    /
    (SELECT COUNT(DISTINCT user_id) FROM orders
     WHERE total > 0 AND status = 'delivered');

-- ============================================================
-- 7. Воронка первой платной покупки
-- ============================================================

-- 56. Дата первого платного доставленного заказа каждого покупателя
SELECT user_id, MIN(order_date)
FROM orders
WHERE total > 0 AND status = 'delivered'
GROUP BY user_id;

-- 57. Самая ранняя запись о начале оформления у каждого пользователя
SELECT MIN(event_time), user_id
FROM events
WHERE event_name = 'checkout_started'
GROUP BY user_id;

-- 58. Даты регистрации, начала оформления и покупки по всем пользователям
SELECT users.user_id, c.first_checkout, p.first_purchase, users.registration_date
FROM users
LEFT JOIN (
    SELECT MIN(event_time) AS first_checkout, user_id
    FROM events
    WHERE event_name = 'checkout_started'
    GROUP BY user_id
) AS c
ON users.user_id = c.user_id
LEFT JOIN (
    SELECT user_id, MIN(order_date) AS first_purchase
    FROM orders
    WHERE total > 0 AND status = 'delivered'
    GROUP BY user_id
) AS p
ON users.user_id = p.user_id;

-- 59. Пользователи, у которых оформление началось после регистрации или одновременно с ней и до покупки
SELECT users.user_id, c.first_checkout, p.first_purchase, users.registration_date
FROM users
LEFT JOIN (
    SELECT MIN(event_time) AS first_checkout, user_id
    FROM events
    WHERE event_name = 'checkout_started'
    GROUP BY user_id
) AS c
ON users.user_id = c.user_id
LEFT JOIN (
    SELECT user_id, MIN(order_date) AS first_purchase
    FROM orders
    WHERE total > 0 AND status = 'delivered'
    GROUP BY user_id
) AS p
ON users.user_id = p.user_id
WHERE c.first_checkout >= users.registration_date
  AND p.first_purchase > c.first_checkout;

-- 60. Число пользователей с последовательностью из трёх шагов
SELECT COUNT(*)
FROM users
LEFT JOIN (
    SELECT MIN(event_time) AS first_checkout, user_id
    FROM events
    WHERE event_name = 'checkout_started'
    GROUP BY user_id
) AS c
ON users.user_id = c.user_id
LEFT JOIN (
    SELECT user_id, MIN(order_date) AS first_purchase
    FROM orders
    WHERE total > 0 AND status = 'delivered'
    GROUP BY user_id
) AS p
ON users.user_id = p.user_id
WHERE c.first_checkout >= users.registration_date
  AND p.first_purchase > c.first_checkout;

-- ============================================================
-- 8. Дополнительные проверки для презентации
-- ============================================================

-- 61. Общая сумма доставленных заказов после скидок
SELECT SUM(total) FROM orders WHERE status = 'delivered';

-- 62. Число записей о начале оформления и число записей с номером заказа
SELECT COUNT(*), COUNT(order_id)
FROM events
WHERE event_name = 'checkout_started';

-- 63. Покупатели без записи о начале оформления
SELECT COUNT(*)
FROM users
LEFT JOIN (
    SELECT MIN(event_time) AS first_checkout, user_id
    FROM events
    WHERE event_name = 'checkout_started'
    GROUP BY user_id
) AS c
ON users.user_id = c.user_id
LEFT JOIN (
    SELECT user_id, MIN(order_date) AS first_purchase
    FROM orders
    WHERE total > 0 AND status = 'delivered'
    GROUP BY user_id
) AS p
ON users.user_id = p.user_id
WHERE p.first_purchase IS NOT NULL AND c.first_checkout IS NULL;

-- 64. Покупатели, у которых первая запись об оформлении появилась после покупки
SELECT COUNT(*)
FROM users
LEFT JOIN (
    SELECT MIN(event_time) AS first_checkout, user_id
    FROM events
    WHERE event_name = 'checkout_started'
    GROUP BY user_id
) AS c
ON users.user_id = c.user_id
LEFT JOIN (
    SELECT user_id, MIN(order_date) AS first_purchase
    FROM orders
    WHERE total > 0 AND status = 'delivered'
    GROUP BY user_id
) AS p
ON users.user_id = p.user_id
WHERE c.first_checkout > p.first_purchase;

-- 65. Покупатели, у которых время оформления и первого заказа совпало
SELECT COUNT(*)
FROM users
LEFT JOIN (
    SELECT MIN(event_time) AS first_checkout, user_id
    FROM events
    WHERE event_name = 'checkout_started'
    GROUP BY user_id
) AS c
ON users.user_id = c.user_id
LEFT JOIN (
    SELECT user_id, MIN(order_date) AS first_purchase
    FROM orders
    WHERE total > 0 AND status = 'delivered'
    GROUP BY user_id
) AS p
ON users.user_id = p.user_id
WHERE c.first_checkout = p.first_purchase;
