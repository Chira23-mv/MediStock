package com.medistock.servlet;

import com.medistock.dao.MedicineDAO;
import com.medistock.model.Medicine;
import com.medistock.util.DB;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet(urlPatterns={"/dashboard","/medicines","/medicine/save","/medicine/delete","/sales","/reports"})
public class AppServlet extends HttpServlet {
    private final MedicineDAO dao=new MedicineDAO();

    @Override public void init() { DB.initialize(); }

    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException {
        String path=req.getServletPath();
        try {
            if(path.equals("/medicine/delete")) {
                dao.delete(Integer.parseInt(req.getParameter("id")));
                resp.sendRedirect(req.getContextPath()+"/medicines?msg=deleted"); return;
            }
            if(path.equals("/medicines")) {
                req.setAttribute("medicines",dao.findAll(req.getParameter("q")));
                req.getRequestDispatcher("/WEB-INF/views/medicines.jsp").forward(req,resp);return;
            }
            if(path.equals("/sales")) {
                req.setAttribute("medicines",dao.findAll(""));
                req.setAttribute("sales",dao.recentSales());
                req.getRequestDispatcher("/WEB-INF/views/sales.jsp").forward(req,resp);return;
            }
             req.setAttribute("stats", dao.stats());
req.setAttribute("sales", dao.recentSales());

req.setAttribute("monthlySales", dao.monthlySales());
req.setAttribute("categoryStock", dao.categoryStock());
req.setAttribute("dailySales", dao.dailySales());
req.setAttribute("topSelling", dao.topSelling());

req.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(req,resp);}
catch(Exception e){throw new ServletException(e);}
    }

    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException {
        req.setCharacterEncoding("UTF-8");
        String path=req.getServletPath();
        try {
            if(path.equals("/medicine/save")) {
                int id=integer(req,"id",0), qty=integer(req,"quantity",-1);
                double price=Double.parseDouble(req.getParameter("price"));
                String name=req.getParameter("name").trim(), category=req.getParameter("category").trim();
                String batch=req.getParameter("batch").trim(), expiry=req.getParameter("expiry");
                if(name.isEmpty()||category.isEmpty()||batch.isEmpty()||qty<0||price<0||expiry==null||!expiry.matches("\\d{4}-\\d{2}-\\d{2}"))
                    throw new IllegalArgumentException("Please enter valid medicine details.");
                dao.save(new Medicine(id,name,category,batch,qty,price,expiry));
                resp.sendRedirect(req.getContextPath()+"/medicines?msg=saved");return;
            }
            if(path.equals("/sales")) {
                dao.sell(integer(req,"medicineId",-1),integer(req,"quantity",-1));
                resp.sendRedirect(req.getContextPath()+"/sales?msg=sold");return;
            }
        } catch(Exception e) {
            resp.sendRedirect(req.getContextPath()+(path.equals("/sales")?"/sales":"/medicines")+"?error="+java.net.URLEncoder.encode(e.getMessage(),java.nio.charset.StandardCharsets.UTF_8));
        }
    }
    private int integer(HttpServletRequest r,String key,int fallback) {
        try{return Integer.parseInt(r.getParameter(key));}catch(Exception e){return fallback;}
    }
}