<%@ page language="java" pageEncoding="utf-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt"%>
<%@ page contentType="text/html; charset=UTF-8" import="java.util.ResourceBundle" %>

<%
	String path = request.getContextPath();
	String __xfProto = request.getHeader("X-Forwarded-Proto");
	String __scheme = (__xfProto != null && __xfProto.length() > 0) ? __xfProto.split(",")[0].trim() : request.getScheme();
	String __xfPort = request.getHeader("X-Forwarded-Port");
	int __port;
	try { __port = (__xfPort != null && __xfPort.length() > 0) ? Integer.parseInt(__xfPort.split(",")[0].trim()) : request.getServerPort(); }
	catch (Exception __e) { __port = "https".equalsIgnoreCase(__scheme) ? 443 : 80; }
	if ("https".equalsIgnoreCase(__scheme) && __port == 80) { __port = 443; }
	String __portPart = (("http".equalsIgnoreCase(__scheme) && __port == 80) || ("https".equalsIgnoreCase(__scheme) && __port == 443)) ? "" : (":" + __port);
	String basePath = __scheme+"://"+request.getServerName()+__portPart+path+"/";
	String base = __scheme + "://" + request.getServerName() + __portPart+"/";
	String bases = __scheme+"://"+request.getServerName()+__portPart+path+"/";


	ResourceBundle res = ResourceBundle.getBundle("config");
	String adminUrl = res.getString("backstage_url");
	String dmUrl = res.getString("dm_url");


%>

