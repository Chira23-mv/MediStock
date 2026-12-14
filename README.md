# MediStock – Pharmacy Management Website

A Core Java web application using Java Servlets, JSP, JDBC and SQLite.

## Features
- Dashboard with product, stock, low-stock and expired-medicine counts
- Add, edit, delete and search medicines
- Record medicine sales and automatically reduce stock
- Recent sales list
- SQLite database is created automatically at `~/medistock.db`

## Requirements
- JDK 17+
- Maven
- Apache Tomcat 10.1+
- VS Code or Eclipse

## Run
1. Open this folder in VS Code.
2. Make sure `java -version` and `mvn -version` work.
3. Build: `mvn clean package`
4. Copy `target/MediStock.war` into Tomcat's `webapps` folder.
5. Start Tomcat.
6. Open `http://localhost:8080/MediStock/`

## Notes
- This project uses Jakarta Servlet 6, so use Tomcat 10.1 or newer (not Tomcat 9).
- The SQLite database is stored in your home directory.
- This is an interview/demo starter. Before production use, add authentication, role permissions, CSRF protection, stronger input validation, audit logging and backups.
- Expiry dates are stored in ISO format (`YYYY-MM-DD`); stock alerts use a threshold of 10 units.
