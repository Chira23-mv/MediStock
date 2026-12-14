<%@ page import="java.util.*,com.medistock.model.Medicine" %><%@ include file="header.jsp" %>
<% List<Medicine> list=(List<Medicine>)request.getAttribute("medicines"); %>
<div class="page-title"><div><h2>Medicine inventory</h2><p>Add, update, search and maintain medicine stock.</p></div></div>
<% if(request.getParameter("msg")!=null){ %><div class="alert success">Medicine information updated successfully.</div><% } if(request.getParameter("error")!=null){ %><div class="alert error"><%=request.getParameter("error")%></div><% } %>
<div class="panel form-panel"><h3 id="formTitle">Add a medicine</h3>
<form method="post" action="<%=ctx%>/medicine/save" class="medicine-form">
<input type="hidden" name="id" id="id" value="0">
<label>Medicine name<input name="name" id="name" required placeholder="e.g. Paracetamol"></label>
<label>Category<input name="category" id="category" required placeholder="e.g. Pain relief"></label>
<label>Batch number<input name="batch" id="batch" required placeholder="e.g. PCM-2026"></label>
<label>Quantity<input type="number" min="0" name="quantity" id="quantity" required></label>
<label>Price (₹)<input type="number" min="0" step="0.01" name="price" id="price" required></label>
<label>Expiry date<input type="date" name="expiry" id="expiry" required></label>
<div class="form-actions"><button class="btn" type="submit">Save medicine</button><button class="btn secondary" type="reset" onclick="resetForm()">Clear</button></div>
</form></div>
<div class="panel"><div class="panel-head"><div><h3>All medicines</h3><p><%=list.size()%> matching records</p></div>
<form class="search" method="get"><input name="q" placeholder="Search name or category..." value="<%=request.getParameter("q")==null?"":request.getParameter("q")%>"><button class="btn" type="submit">Search</button></form></div>
<div class="table-wrap"><table><thead><tr><th>Name</th><th>Category</th><th>Batch</th><th>Stock</th><th>Price</th><th>Expiry</th><th>Actions</th></tr></thead><tbody>
<% if(list.isEmpty()){ %><tr><td colspan="7" class="empty">No medicines found. Add your first medicine above.</td></tr><% } for(Medicine m:list){ %>
<tr><td><b><%=m.getName()%></b></td><td><%=m.getCategory()%></td><td><%=m.getBatch()%></td><td><span class="pill <%=m.getQuantity()<=10?"low":""%>"><%=m.getQuantity()%></span></td><td>₹ <%=String.format("%.2f",m.getPrice())%></td><td><%=m.getExpiry()%></td>
<td><button class="link-btn" type="button" onclick="editMedicine(<%=m.getId()%>,'<%=m.getName().replace("'","\\'")%>','<%=m.getCategory().replace("'","\\'")%>','<%=m.getBatch().replace("'","\\'")%>',<%=m.getQuantity()%>,<%=m.getPrice()%>,'<%=m.getExpiry()%>')">Edit</button> · <a class="delete" href="<%=ctx%>/medicine/delete?id=<%=m.getId()%>" onclick="return confirm('Delete this medicine?')">Delete</a></td></tr>
<% } %></tbody></table></div></div>
<script>
function editMedicine(id,name,category,batch,quantity,price,expiry){
 document.getElementById('id').value=id;document.getElementById('name').value=name;
 document.getElementById('category').value=category;document.getElementById('batch').value=batch;
 document.getElementById('quantity').value=quantity;document.getElementById('price').value=price;
 document.getElementById('expiry').value=expiry;document.getElementById('formTitle').innerText='Edit medicine';
 window.scrollTo({top:0,behavior:'smooth'});
}
function resetForm(){setTimeout(()=>{document.getElementById('id').value=0;document.getElementById('formTitle').innerText='Add a medicine';},0);}
</script>
<%@ include file="footer.jsp" %>