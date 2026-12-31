// Só acrescente itens ao final. Nunca altere um script que já rodou:
// o driver guarda quantos scripts foram aplicados.
public let sqliteMigrations: [String] = [
    """
    create table tasks (
        id integer primary key autoincrement,
        title text not null,
        done integer not null default 0
    )
    """
]

public let postgresMigrations: [[String]] = [
    [
        """
        create table tasks (
            id integer generated always as identity primary key,
            title text not null,
            done boolean not null default false
        )
        """
    ]
]
