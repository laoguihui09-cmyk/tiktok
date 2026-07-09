<%@ page language="java" pageEncoding="utf-8"%>

<nav>
	<ul class="pager" style="text-align: left;">

	    <li><a href="javascript:goUrl('1')">首页</a></li>
	    <li><a href="javascript:goUrl('${pageNo - 1}')">上一页</a></li>

		<li><a style="color:red">${pageNo}</a></li>

		<li><a href="javascript:goUrl('${pageNo + 1}')">下一页</a></li>

		<c:catch var="pageErr">
		<c:if test="${page.totalElements > 0 && page.totalElements < 100000000}">
		    <li><a href="javascript:goUrl('${page.totalPage}')">尾页</a></li>
		    <li style="margin-left:15px;line-height:34px;color:#666;">第 ${pageNo} / ${page.totalPage} 页，共 ${page.totalElements} 条</li>
		</c:if>
		<c:if test="${empty page.totalElements || page.totalElements <= 0 || page.totalElements >= 100000000}">
		    <li><a href="javascript:goUrl('1000000')">尾页</a></li>
		</c:if>
		</c:catch>
		<c:if test="${not empty pageErr}">
		    <li><a href="javascript:goUrl('1000000')">尾页</a></li>
		</c:if>

		<li style="margin-left:15px;line-height:34px;">
			跳至
			<input type="number" min="1" id="__jumpPageNo" style="width:60px;height:28px;padding:2px 6px;margin:0 4px;border:1px solid #ccc;border-radius:4px;text-align:center;" onkeydown="if(event.keyCode==13){__doJump();return false;}">
			页
			<a href="javascript:__doJump();" style="margin-left:6px;padding:4px 10px;border:1px solid #1890ff;color:#1890ff;border-radius:4px;text-decoration:none;">跳转</a>
		</li>
	</ul>
</nav>
<script>
function __doJump(){
	var v = document.getElementById('__jumpPageNo').value;
	v = parseInt(v, 10);
	if(!v || v < 1){ alert('请输入有效页码'); return; }
	if(typeof goUrl === 'function'){ goUrl(String(v)); }
}
</script>

