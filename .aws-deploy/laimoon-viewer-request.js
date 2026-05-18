function handler(event) {
  var request = event.request;
  var uri = request.uri;

  var slashRedirects = {
    "/about": "/about/",
    "/contents/faq": "/contents/faq/",
    "/page/privacy-policy": "/page/privacy-policy/",
    "/page/terms-of-use": "/page/terms-of-use/",
    "/contactus": "/contactus/"
  };

  if (slashRedirects[uri]) {
    return permanentRedirect(slashRedirects[uri], request.querystring);
  }

  if (uri === "/") {
    request.uri = "/index.html";
    return request;
  }

  var staticDirectories = {
    "/about/": true,
    "/contents/faq/": true,
    "/page/privacy-policy/": true,
    "/page/terms-of-use/": true,
    "/contactus/": true
  };

  if (staticDirectories[uri]) {
    request.uri = uri + "index.html";
    return request;
  }

  if (uri.indexOf("/about/") === 0 ||
      uri.indexOf("/contents/") === 0 ||
      uri.indexOf("/page/") === 0) {
    return request;
  }

  if (uri === "/index.html") {
    return request;
  }

  return permanentRedirect("https://courses.laimoon.com" + uri, request.querystring);
}

function permanentRedirect(location, querystring) {
  var query = serializeQuerystring(querystring);
  return {
    statusCode: 301,
    statusDescription: "Moved Permanently",
    headers: {
      location: { value: location + query },
      "cache-control": { value: "max-age=3600" }
    }
  };
}

function serializeQuerystring(querystring) {
  var pairs = [];
  for (var name in querystring) {
    if (querystring[name].multiValue) {
      for (var i = 0; i < querystring[name].multiValue.length; i++) {
        pairs.push(name + "=" + querystring[name].multiValue[i].value);
      }
    } else if (querystring[name].value === "") {
      pairs.push(name);
    } else {
      pairs.push(name + "=" + querystring[name].value);
    }
  }
  return pairs.length ? "?" + pairs.join("&") : "";
}
