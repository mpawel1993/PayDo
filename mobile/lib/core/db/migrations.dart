import 'migration.dart';

final List<Migration> appMigrations = [
  Migration(1, (db) => db.execute('CREATE TABLE app_meta (key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)')),
  Migration(2, (db) => db.execute('CREATE TABLE user_settings (key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)')),
  Migration(3, (db) async {
    await db.execute('''
      CREATE TABLE bill_templates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        start_month INTEGER NOT NULL,
        end_month INTEGER,
        created_at INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE bill_payments (
        template_id INTEGER NOT NULL REFERENCES bill_templates (id) ON DELETE CASCADE,
        month INTEGER NOT NULL,
        paid_at INTEGER NOT NULL,
        PRIMARY KEY (template_id, month)
      )''');
  }),
  Migration(4, (db) async {
    await db.execute('''
      CREATE TABLE bill_entries (
        template_id INTEGER NOT NULL REFERENCES bill_templates (id) ON DELETE CASCADE,
        month INTEGER NOT NULL,
        due_date INTEGER,
        paid_at INTEGER,
        PRIMARY KEY (template_id, month)
      )''');
    await db.execute('INSERT INTO bill_entries (template_id, month, paid_at) SELECT template_id, month, paid_at FROM bill_payments');
    await db.execute('DROP TABLE bill_payments');
  }),
  Migration(5, (db) => db.execute('ALTER TABLE bill_templates ADD COLUMN due_day INTEGER')),
  Migration(6, (db) => db.execute('ALTER TABLE bill_templates ADD COLUMN one_off INTEGER NOT NULL DEFAULT 0')),
  Migration(7, (db) async {
    await db.execute('''
      CREATE TABLE todo_tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        date INTEGER NOT NULL,
        time INTEGER,
        done INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )''');
    await db.execute('CREATE INDEX todo_tasks_date ON todo_tasks (date)');
    await db.execute('''
      CREATE TABLE todo_recurring (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        weekday INTEGER NOT NULL,
        time INTEGER,
        start_date INTEGER NOT NULL,
        end_date INTEGER,
        created_at INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE todo_recurring_done (
        recurring_id INTEGER NOT NULL REFERENCES todo_recurring (id) ON DELETE CASCADE,
        date INTEGER NOT NULL,
        PRIMARY KEY (recurring_id, date)
      )''');
  }),
  Migration(8, (db) => db.execute('ALTER TABLE todo_tasks ADD COLUMN end_time INTEGER')),
  Migration(9, (db) => db.execute('ALTER TABLE todo_recurring ADD COLUMN end_time INTEGER')),
  Migration(10, (db) async {
    await db.execute('ALTER TABLE todo_tasks ADD COLUMN description TEXT');
    await db.execute('ALTER TABLE todo_recurring ADD COLUMN description TEXT');
  }),
  Migration(11, (db) async {
    await db.execute('ALTER TABLE todo_tasks ADD COLUMN reminder TEXT');
    await db.execute('ALTER TABLE todo_recurring ADD COLUMN reminder TEXT');
  }),
];
