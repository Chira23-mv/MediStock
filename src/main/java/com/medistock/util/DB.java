package com.medistock.util;

import java.sql.*;

public class DB {
    private static final String URL = "jdbc:sqlite:" + System.getProperty("user.home") + "/medistock.db";

    public static Connection getConnection() throws SQLException {
    try {
        Class.forName("org.sqlite.JDBC");
    } catch (ClassNotFoundException e) {
        throw new SQLException("SQLite JDBC driver not found", e);
    }

    return DriverManager.getConnection(URL);
}

    public static void initialize() {
        String medicines = """
            CREATE TABLE IF NOT EXISTS medicines(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL, category TEXT NOT NULL,
              batch TEXT NOT NULL, quantity INTEGER NOT NULL,
              price REAL NOT NULL, expiry TEXT NOT NULL
            )""";
        String sales = """
            CREATE TABLE IF NOT EXISTS sales(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              medicine_id INTEGER NOT NULL, medicine_name TEXT NOT NULL,
              quantity INTEGER NOT NULL, total REAL NOT NULL,
              sold_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
            )""";
        try (Connection c = getConnection(); Statement s = c.createStatement()) {
            s.execute(medicines);
            s.execute(sales);
        } catch (SQLException e) {
            throw new RuntimeException("Database initialization failed", e);
        }
    }
}