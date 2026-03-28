# organization_structure

## Описание проекта
Данный проект представляет собой базу данных организационной структуры компании.

Цель проекта — продемонстрировать:
- работу с иерархическими данными;
- использование рекурсивных запросов (WITH RECURSIVE);
- анализ связей между сотрудниками, отделами, проектами и задачами.

---

## Структура базы данных

### Таблицы

#### 1. Departments — отделы
- `DepartmentID` — идентификатор (PRIMARY KEY)
- `DepartmentName` — название отдела

#### 2. Roles — роли
- `RoleID` — идентификатор (PRIMARY KEY)
- `RoleName` — название роли

#### 3. Employees — сотрудники
- `EmployeeID` — идентификатор (PRIMARY KEY)
- `Name` — имя сотрудника
- `Position` — должность
- `ManagerID` — руководитель (FOREIGN KEY → Employees)
- `DepartmentID` — отдел (FOREIGN KEY → Departments)
- `RoleID` — роль (FOREIGN KEY → Roles)

#### 4. Projects — проекты
- `ProjectID` — идентификатор (PRIMARY KEY)
- `ProjectName` — название проекта
- `StartDate`, `EndDate`
- `DepartmentID` — отдел (FOREIGN KEY → Departments)

#### 5. Tasks — задачи
- `TaskID` — идентификатор (PRIMARY KEY)
- `TaskName` — название задачи
- `AssignedTo` — сотрудник (FOREIGN KEY → Employees)
- `ProjectID` — проект (FOREIGN KEY → Projects)

---

## Используемые технологии
- SQL (PostgreSQL)

---

## Содержимое проекта

- `create_tables.sql`
- `insert_data.sql`
- `task1.sql` – `task3.sql`

---

## Описание задач

### Задача 1
Рекурсивно найти всех сотрудников, подчиняющихся Ивану Иванову (EmployeeID = 1), включая:
- его самого;
- всех прямых и косвенных подчинённых.

Вывести:
- данные сотрудника;
- отдел и роль;
- список проектов;
- список задач.

---

### Задача 2
Расширить предыдущий запрос и дополнительно вывести:
- общее количество задач сотрудника;
- количество его прямых подчинённых.

---

### Задача 3
Найти сотрудников с ролью "Менеджер", у которых есть подчинённые.

Вывести:
- информацию о сотруднике;
- проекты и задачи;
- общее количество всех подчинённых (включая вложенные уровни).

---

## Пример запроса

```sql
WITH RECURSIVE Subordinates AS (
    SELECT *
    FROM Employees
    WHERE EmployeeID = 1
)
SELECT * FROM Subordinates;


Как запустить проект:
1. Создать базу данных (например, organization)
2. Выполнить:
	- create_tables.sql
	- insert_data.sql
3. Запустить:
	- task1.sql – task3.sql.