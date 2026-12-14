<%@ page import="java.util.*,com.medistock.model.Medicine" %><%@ include file="header.jsp" %>
<% List<Medicine> meds=(List<Medicine>)request.getAttribute("medicines"); List<Map<String,Object>> sales=(List<Map<String,Object>>)request.getAttribute("sales"); %>
<div class="page-title"><div><h2>Sales & billing</h2><p>Record a sale and update stock automatically.</p></div></div>
<% if(request.getParameter("msg")!=null){ %><div class="alert success">Sale recorded and stock updated.</div><% } if(request.getParameter("error")!=null){ %><div class="alert error"><%=request.getParameter("error")%></div><% } %>
<div class="panel form-panel"><h3>Record a sale</h3><form method="post" action="<%=ctx%>/sales" class="sale-form">
<label>Select medicine<select name="medicineId" required><option value="">Choose medicine</option><% for(Medicine m:meds){ %><option value="<%=m.getId()%>"><%=m.getName()%> — stock: <%=m.getQuantity()%> — ₹<%=m.getPrice()%></option><% } %></select></label>
<label>Quantity sold<input type="number" name="quantity" min="1" required></label><button class="btn" type="submit">Complete sale</button></form></div>
<div class="panel"><div class="panel-head"><div><h3>Recent transactions</h3><p>Latest 8 sales</p></div></div><div class="table-wrap"><table><thead><tr><th>Medicine</th><th>Quantity</th><th>Total</th><th>Sold at</th></tr></thead><tbody>
<% if(sales.isEmpty()){ %><tr><td colspan="4" class="empty">No sales yet.</td></tr><% } for(Map<String,Object>x:sales){ %><tr><td><b><%=x.get("name")%></b></td><td><%=x.get("quantity")%></td><td>₹ <%=String.format("%.2f",x.get("total"))%></td><td><%=x.get("date")%></td></tr><% } %>
</tbody></table></div></div><%@ include file="footer.jsp" %>