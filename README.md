# Shoe Sales Database System

База данных для управления продажами обуви (PostgreSQL, 3НФ).

## Описание

Нормализованная реляционная база данных (3-я нормальная форма) для компании по продаже обуви. Система отслеживает товары, клиентов, заказы и складские операции.

## Структура БД

**9 таблиц:**
- `categories` - Категории обуви
- `manufacturers` - Производители
- `positions` - Должности сотрудников
- `customers` - Клиенты
- `sellers` - Продавцы
- `warehouses` - Склады
- `products` - Товары
- `orders` - Заказы
- `order_items` - Позиции заказов

**ER-диаграмма:** `docs/er_diagram.pdf`

## Структура проекта

```
├── data/            # CSV файлы с данными
├── database/        # SQL скрипты
│   ├── create_database.sql
│   ├── create_tables.sql
│   └── import_data.sql
├── docs/
│   └── er_diagram.pdf
└── README.md
```

## Установка

**Требования:** PostgreSQL 12+

**Шаги:**

1. Создать БД:
```bash
psql -U postgres -f database/create_database.sql
```

2. Создать таблицы:
```bash
psql -U postgres -d shoe_sales -f database/create_tables.sql
```

3. Импортировать данные:
```bash
psql -U postgres -d shoe_sales -f database/import_data.sql
```
