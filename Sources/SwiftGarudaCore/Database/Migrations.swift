// Só acrescente itens ao final. Nunca altere um script que já rodou:
// o SQLite guarda quantos scripts foram aplicados em `user_version`.
public let appMigrations: [String] = [
    """
    create table tasks (
        id integer primary key autoincrement,
        title text not null,
        done integer not null default 0
    )
    """
]
