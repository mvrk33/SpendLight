/// The tables of every version that can make a backup, exactly as SQLite holds
/// them. A backup is first put into the tables it came from, and then goes
/// through the same upgrades as a database on the phone.
///
/// Never edit a published version. When the tables change, add the new one. A
/// test fails until that is done.
library;

const backupSchemas = <int, List<String>>{
  6: [
    r'''CREATE TABLE "settings" ("key" TEXT NOT NULL, "value" TEXT NOT NULL, PRIMARY KEY ("key")) STRICT''',
    r'''CREATE TABLE "categories" ("created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, "id" TEXT NOT NULL, "name" TEXT NULL, "built_in" TEXT NULL, "icon" TEXT NULL, "bucket" TEXT NOT NULL, "sort_order" INTEGER NOT NULL, "archived_at" INTEGER NULL, PRIMARY KEY ("id")) STRICT''',
    r'''CREATE TABLE "budget_months" ("created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, "id" TEXT NOT NULL, "start_day" TEXT NOT NULL, "end_day" TEXT NOT NULL, "salary_override" INTEGER NULL, "salary_state" TEXT NOT NULL DEFAULT 'expected', "salary_received_at" INTEGER NULL, "is_set_up" INTEGER NOT NULL DEFAULT 0 CHECK ("is_set_up" IN (0, 1)), "carry_in" INTEGER NOT NULL DEFAULT 0, "carry_decided_on" INTEGER NULL, PRIMARY KEY ("id")) STRICT''',
    r'''CREATE TABLE "salary_rates" ("created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, "from_month" TEXT NOT NULL, "amount" INTEGER NOT NULL CHECK("amount" >= 0), PRIMARY KEY ("from_month")) STRICT''',
    r'''CREATE TABLE "fixed_series" ("created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, "id" TEXT NOT NULL, "due_day" INTEGER NULL CHECK("due_day" BETWEEN 1 AND 31), "last_day" TEXT NULL, PRIMARY KEY ("id")) STRICT''',
    r'''CREATE TABLE "fixed_items" ("created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, "id" TEXT NOT NULL, "month_id" TEXT NOT NULL REFERENCES budget_months (id), "series_id" TEXT NOT NULL REFERENCES fixed_series (id), "occurrence" INTEGER NOT NULL DEFAULT 1, "name" TEXT NOT NULL, "category_id" TEXT NOT NULL REFERENCES categories (id), "planned" INTEGER NOT NULL CHECK("planned" >= 0), "actual" INTEGER NULL CHECK("actual" >= 0), "status" TEXT NOT NULL DEFAULT 'open', "due_date" TEXT NULL, "paid_at" INTEGER NULL, "batch_id" TEXT NULL, PRIMARY KEY ("id"), UNIQUE ("month_id", "series_id", "occurrence")) STRICT''',
    r'''CREATE TABLE "entries" ("created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, "id" TEXT NOT NULL, "month_id" TEXT NOT NULL REFERENCES budget_months (id), "kind" TEXT NOT NULL, "amount" INTEGER NOT NULL CHECK("amount" > 0), "day" TEXT NOT NULL, "category_id" TEXT NULL REFERENCES categories (id), "note" TEXT NOT NULL DEFAULT '', "refers_to" TEXT NULL REFERENCES entries (id), "batch_id" TEXT NULL, PRIMARY KEY ("id")) STRICT''',
    r'''CREATE TABLE "balance_checks" ("created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, "id" TEXT NOT NULL, "month_id" TEXT NOT NULL REFERENCES budget_months (id), "day" TEXT NOT NULL, "checked_at" INTEGER NOT NULL, "in_hand" INTEGER NOT NULL, PRIMARY KEY ("id")) STRICT''',
    r'''CREATE INDEX entries_by_month ON entries (month_id, day)''',
  ],
};
