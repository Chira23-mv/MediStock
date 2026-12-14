
<%@ page import="java.util.*" %>
<%!
private String chartLabel(String value) {
    if (value == null) return "";
    return value.replace("\\", "\\\\")
                .replace("'", "\\'")
                .replace("\r", " ")
                .replace("\n", " ");
}
%>
<%@ include file="header.jsp" %>

<%
Map<String,Object> s = (Map<String,Object>)request.getAttribute("stats");
List<Map<String,Object>> sales = (List<Map<String,Object>>)request.getAttribute("sales");
List<Map<String,Object>> monthly = (List<Map<String,Object>>)request.getAttribute("monthlySales");
List<Map<String,Object>> categories = (List<Map<String,Object>>)request.getAttribute("categoryStock");
List<Map<String,Object>> daily = (List<Map<String,Object>>)request.getAttribute("dailySales");
List<Map<String,Object>> top = (List<Map<String,Object>>)request.getAttribute("topSelling");
%>

<div class="page-title">
    <div>
        <h2>Dashboard overview</h2>
        <p>Monitor your pharmacy performance and inventory.</p>
    </div>
    <a class="btn" href="<%=ctx%>/medicines">＋ Add medicine</a>
</div>

<section class="stats">
    <div class="stat">
        <span>Total medicines</span>
        <strong><%=s.get("products")%></strong>
        <small>Medicine types</small>
    </div>
    <div class="stat">
        <span>Total units in stock</span>
        <strong><%=s.get("units")%></strong>
        <small>Across all products</small>
    </div>
    <div class="stat warning">
        <span>Low-stock products</span>
        <strong><%=s.get("low")%></strong>
        <small>10 units or fewer</small>
    </div>
    <div class="stat danger">
        <span>Expired products</span>
        <strong><%=s.get("expired")%></strong>
        <small>Check these batches</small>
    </div>
</section>

<section class="stats">
    <div class="stat revenue-card">
        <span>Today's revenue</span>
        <strong>₹ <%=String.format("%.2f",s.get("todaySales"))%></strong>
        <small>Sales recorded today</small>
    </div>
</section>

<div class="chart-grid">
    <div class="panel chart-panel">
        <h3>Monthly sales</h3>
        <p>Revenue generated each month</p>
        <div class="chart-box">
            <canvas id="monthlyChart"></canvas>
        </div>
    </div>

    <div class="panel chart-panel">
        <h3>Medicine categories</h3>
        <p>Available stock by category</p>
        <div class="chart-box">
            <canvas id="categoryChart"></canvas>
        </div>
    </div>

    <div class="panel chart-panel">
        <h3>Daily sales trend</h3>
        <p>Revenue over the last seven days</p>
        <div class="chart-box">
            <canvas id="dailyChart"></canvas>
        </div>
    </div>

    <div class="panel chart-panel">
        <h3>Top-selling medicines</h3>
        <p>Medicines ranked by units sold</p>
        <div class="chart-box">
            <canvas id="topChart"></canvas>
        </div>
    </div>
</div>

<div class="panel">
    <div class="panel-head">
        <div>
            <h3>Recent sales</h3>
            <p>Latest recorded transactions</p>
        </div>
        <a href="<%=ctx%>/sales">View sales →</a>
    </div>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Medicine</th>
                    <th>Quantity</th>
                    <th>Total</th>
                    <th>Date</th>
                </tr>
            </thead>
            <tbody>
            <% if(sales.isEmpty()) { %>
                <tr><td colspan="4" class="empty">No sales recorded yet.</td></tr>
            <% } else for(Map<String,Object> x : sales) { %>
                <tr>
                    <td><b><%=x.get("name")%></b></td>
                    <td><%=x.get("quantity")%></td>
                    <td>₹ <%=String.format("%.2f",x.get("total"))%></td>
                    <td><%=x.get("date")%></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<script>
const monthlyLabels = [
<% for(Map<String,Object> x : monthly) { %>
    '<%=chartLabel((String)x.get("label"))%>',
<% } %>
];

const monthlyValues = [
<% for(Map<String,Object> x : monthly) { %>
    <%=x.get("value")%>,
<% } %>
];

const categoryLabels = [
<% for(Map<String,Object> x : categories) { %>
    '<%=chartLabel((String)x.get("label"))%>',
<% } %>
];

const categoryValues = [
<% for(Map<String,Object> x : categories) { %>
    <%=x.get("value")%>,
<% } %>
];

const dailyLabels = [
<% for(Map<String,Object> x : daily) { %>
    '<%=chartLabel((String)x.get("label"))%>',
<% } %>
];

const dailyValues = [
<% for(Map<String,Object> x : daily) { %>
    <%=x.get("value")%>,
<% } %>
];

const topLabels = [
<% for(Map<String,Object> x : top) { %>
    '<%=chartLabel((String)x.get("label"))%>',
<% } %>
];

const topValues = [
<% for(Map<String,Object> x : top) { %>
    <%=x.get("value")%>,
<% } %>
];

new Chart(document.getElementById('monthlyChart'), {
    type: 'bar',
    data: {
        labels: monthlyLabels,
        datasets: [{
            label: 'Revenue (₹)',
            data: monthlyValues,
            backgroundColor: '#3478f6',
            borderRadius: 7
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: { legend: { display: false } }
    }
});

new Chart(document.getElementById('categoryChart'), {
    type: 'doughnut',
    data: {
        labels: categoryLabels,
        datasets: [{
            data: categoryValues,
            backgroundColor: ['#3478f6','#24b47e','#f5a623','#a78bfa','#f06b8b','#36b9cc']
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: false
    }
});

new Chart(document.getElementById('dailyChart'), {
    type: 'line',
    data: {
        labels: dailyLabels,
        datasets: [{
            label: 'Revenue (₹)',
            data: dailyValues,
            borderColor: '#3478f6',
            backgroundColor: 'rgba(52,120,246,0.12)',
            fill: true,
            tension: 0.4
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: { legend: { display: false } }
    }
});

new Chart(document.getElementById('topChart'), {
    type: 'bar',
    data: {
        labels: topLabels,
        datasets: [{
            label: 'Units sold',
            data: topValues,
            backgroundColor: '#24b47e',
            borderRadius: 7
        }]
    },
    options: {
        indexAxis: 'y',
        responsive: true,
        maintainAspectRatio: false,
        plugins: { legend: { display: false } }
    }
});
</script>

<%@ include file="footer.jsp" %>
