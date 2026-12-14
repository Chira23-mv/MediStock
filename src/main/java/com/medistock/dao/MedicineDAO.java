package com.medistock.dao;

import com.medistock.model.Medicine;
import com.medistock.util.DB;
import java.sql.*;
import java.util.*;

public class MedicineDAO {
    public List<Medicine> findAll(String search) throws SQLException {
        List<Medicine> list = new ArrayList<>();
        String sql = "SELECT * FROM medicines WHERE name LIKE ? OR category LIKE ? ORDER BY id DESC";
        try (Connection c=DB.getConnection(); PreparedStatement p=c.prepareStatement(sql)) {
            String q="%"+(search==null?"":search)+"%"; p.setString(1,q); p.setString(2,q);
            try(ResultSet r=p.executeQuery()) {
                while(r.next()) list.add(map(r));
            }
        }
        return list;
    }
    public Medicine find(int id) throws SQLException {
        try(Connection c=DB.getConnection(); PreparedStatement p=c.prepareStatement("SELECT * FROM medicines WHERE id=?")) {
            p.setInt(1,id); try(ResultSet r=p.executeQuery()){return r.next()?map(r):null;}
        }
    }
    public void save(Medicine m) throws SQLException {
        String sql = m.getId()==0
          ? "INSERT INTO medicines(name,category,batch,quantity,price,expiry) VALUES(?,?,?,?,?,?)"
          : "UPDATE medicines SET name=?,category=?,batch=?,quantity=?,price=?,expiry=? WHERE id=?";
        try(Connection c=DB.getConnection(); PreparedStatement p=c.prepareStatement(sql)) {
            p.setString(1,m.getName()); p.setString(2,m.getCategory()); p.setString(3,m.getBatch());
            p.setInt(4,m.getQuantity()); p.setDouble(5,m.getPrice()); p.setString(6,m.getExpiry());
            if(m.getId()!=0)p.setInt(7,m.getId()); p.executeUpdate();
        }
    }
    public void delete(int id) throws SQLException {
        try(Connection c=DB.getConnection(); PreparedStatement p=c.prepareStatement("DELETE FROM medicines WHERE id=?")) {
            p.setInt(1,id); p.executeUpdate();
        }
    }
    public void sell(int id,int qty) throws SQLException {
        try(Connection c=DB.getConnection()) {
            c.setAutoCommit(false);
            try(PreparedStatement p=c.prepareStatement("SELECT name,quantity,price FROM medicines WHERE id=?")) {
                p.setInt(1,id);
                try(ResultSet r=p.executeQuery()) {
                    if(!r.next()) throw new SQLException("Medicine not found.");
                    int stock=r.getInt("quantity");
                    if(qty<=0 || qty>stock) throw new SQLException("Invalid quantity or insufficient stock.");
                    String name=r.getString("name"); double total=qty*r.getDouble("price");
                    try(PreparedStatement u=c.prepareStatement("UPDATE medicines SET quantity=quantity-? WHERE id=?");
                        PreparedStatement s=c.prepareStatement("INSERT INTO sales(medicine_id,medicine_name,quantity,total) VALUES(?,?,?,?)")) {
                        u.setInt(1,qty);u.setInt(2,id);u.executeUpdate();
                        s.setInt(1,id);s.setString(2,name);s.setInt(3,qty);s.setDouble(4,total);s.executeUpdate();
                    }
                }
            }
            c.commit();
        } catch(SQLException e) { throw e; }
    }
    public Map<String,Object> stats() throws SQLException {
        Map<String,Object> m=new HashMap<>();
        try(Connection c=DB.getConnection(); Statement s=c.createStatement()) {
            try(ResultSet r=s.executeQuery("SELECT COUNT(*) c, COALESCE(SUM(quantity),0) q, COALESCE(SUM(CASE WHEN quantity<=10 THEN 1 ELSE 0 END),0) low FROM medicines")) {
                r.next();m.put("products",r.getInt("c"));m.put("units",r.getInt("q"));m.put("low",r.getInt("low"));
            }
            try(ResultSet r=s.executeQuery("SELECT COUNT(*) c FROM medicines WHERE date(expiry)<date('now')")) {r.next();m.put("expired",r.getInt("c"));}
            try(ResultSet r=s.executeQuery("SELECT COALESCE(SUM(total),0) t FROM sales WHERE date(sold_at)=date('now')")) {r.next();m.put("todaySales",r.getDouble("t"));}
        }
        return m;
    }
    public List<Map<String,Object>> recentSales() throws SQLException {
        List<Map<String,Object>> out=new ArrayList<>();
        try(Connection c=DB.getConnection();Statement s=c.createStatement();
            ResultSet r=s.executeQuery("SELECT * FROM sales ORDER BY id DESC LIMIT 8")) {
            while(r.next()){Map<String,Object>x=new HashMap<>();x.put("name",r.getString("medicine_name"));x.put("quantity",r.getInt("quantity"));x.put("total",r.getDouble("total"));x.put("date",r.getString("sold_at"));out.add(x);}
        } return out;
    }

public List<Map<String,Object>> monthlySales() throws SQLException {
    List<Map<String,Object>> out = new ArrayList<>();
    String sql = """
        SELECT strftime('%Y-%m', sold_at) AS month,
               SUM(total) AS revenue
        FROM sales
        WHERE date(sold_at) >= date('now','-5 months','start of month')
        GROUP BY strftime('%Y-%m', sold_at)
        ORDER BY month
        """;

    try (Connection c = DB.getConnection();
         Statement s = c.createStatement();
         ResultSet r = s.executeQuery(sql)) {
        while (r.next()) {
            Map<String,Object> row = new HashMap<>();
            row.put("label", r.getString("month"));
            row.put("value", r.getDouble("revenue"));
            out.add(row);
        }
    }
    return out;
}

public List<Map<String,Object>> categoryStock() throws SQLException {
    List<Map<String,Object>> out = new ArrayList<>();
    String sql = """
        SELECT category, SUM(quantity) AS units
        FROM medicines
        GROUP BY category
        ORDER BY units DESC
        """;

    try (Connection c = DB.getConnection();
         Statement s = c.createStatement();
         ResultSet r = s.executeQuery(sql)) {
        while (r.next()) {
            Map<String,Object> row = new HashMap<>();
            row.put("label", r.getString("category"));
            row.put("value", r.getInt("units"));
            out.add(row);
        }
    }
    return out;
}

public List<Map<String,Object>> dailySales() throws SQLException {
    List<Map<String,Object>> out = new ArrayList<>();
    String sql = """
        SELECT date(sold_at) AS sale_date, SUM(total) AS revenue
        FROM sales
        WHERE date(sold_at) >= date('now','-6 days')
        GROUP BY date(sold_at)
        ORDER BY sale_date
        """;

    try (Connection c = DB.getConnection();
         Statement s = c.createStatement();
         ResultSet r = s.executeQuery(sql)) {
        while (r.next()) {
            Map<String,Object> row = new HashMap<>();
            row.put("label", r.getString("sale_date"));
            row.put("value", r.getDouble("revenue"));
            out.add(row);
        }
    }
    return out;
}

public List<Map<String,Object>> topSelling() throws SQLException {
    List<Map<String,Object>> out = new ArrayList<>();
    String sql = """
        SELECT medicine_name, SUM(quantity) AS units
        FROM sales
        GROUP BY medicine_name
        ORDER BY units DESC
        LIMIT 5
        """;

    try (Connection c = DB.getConnection();
         Statement s = c.createStatement();
         ResultSet r = s.executeQuery(sql)) {
        while (r.next()) {
            Map<String,Object> row = new HashMap<>();
            row.put("label", r.getString("medicine_name"));
            row.put("value", r.getInt("units"));
            out.add(row);
        }
    }
    return out;
}

    private Medicine map(ResultSet r)throws SQLException {
        return new Medicine(r.getInt("id"),r.getString("name"),r.getString("category"),r.getString("batch"),r.getInt("quantity"),r.getDouble("price"),r.getString("expiry"));
    }
}