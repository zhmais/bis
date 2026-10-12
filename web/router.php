<?php
/**
 * Serve o build web do Flutter e faz proxy de /bis_painel para a API.
 * Same-origin evita CORS.
 *
 * Alvo da API (nesta ordem):
 * 1) query ?bis_api_base=http://host:porta
 * 2) header X-BIS-API-Base
 * 3) env BIS_API_BASE
 * Sem alvo válido → 400 imediato (não tenta localhost e não trava o login).
 */
$uri = urldecode(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));

/**
 * Resolve o alvo da API (query, header ou env).
 * @return string|false
 */
function bis_resolve_api_base() {
    $apiBase = '';
    if (!empty($_GET['bis_api_base'])) {
        $apiBase = trim($_GET['bis_api_base']);
    } elseif (!empty($_SERVER['HTTP_X_BIS_API_BASE'])) {
        $apiBase = trim($_SERVER['HTTP_X_BIS_API_BASE']);
    } else {
        $env = getenv('BIS_API_BASE');
        if ($env !== false && trim($env) !== '') {
            $apiBase = trim($env);
        }
    }
    if ($apiBase === '' || !preg_match('#^https?://[^\s]+$#i', $apiBase)) {
        return false;
    }
    return rtrim($apiBase, '/');
}

/**
 * Encaminha a requisição ao $target e devolve a resposta.
 */
function bis_proxy_request($target, $apiBase) {
    $headers = array();
    foreach ($_SERVER as $key => $value) {
        if (strpos($key, 'HTTP_') !== 0) {
            continue;
        }
        $name = str_replace(' ', '-', ucwords(strtolower(str_replace('_', ' ', substr($key, 5)))));
        $lower = strtolower($name);
        if ($lower === 'host' || $lower === 'x-bis-api-base' || $lower === 'content-length') {
            continue;
        }
        $headers[] = $name . ': ' . $value;
    }
    if (!empty($_SERVER['CONTENT_TYPE'])) {
        $headers[] = 'Content-Type: ' . $_SERVER['CONTENT_TYPE'];
    }

    $body = file_get_contents('php://input');
    if ($body === false) {
        $body = '';
    }
    $method = $_SERVER['REQUEST_METHOD'];

    $statusCode = 502;
    $response = false;
    $responseHeaders = array();

    if (function_exists('curl_init')) {
        $ch = curl_init($target);
        curl_setopt($ch, CURLOPT_CUSTOMREQUEST, $method);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
        curl_setopt($ch, CURLOPT_HEADER, true);
        curl_setopt($ch, CURLOPT_TIMEOUT, 60);
        curl_setopt($ch, CURLOPT_CONNECTTIMEOUT, 10);
        curl_setopt($ch, CURLOPT_IPRESOLVE, CURL_IPRESOLVE_V4);
        if ($method !== 'GET' && $method !== 'HEAD') {
            curl_setopt($ch, CURLOPT_POSTFIELDS, $body);
        }
        $raw = curl_exec($ch);
        if ($raw !== false) {
            $statusCode = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
            $headerSize = (int) curl_getinfo($ch, CURLINFO_HEADER_SIZE);
            $headerText = substr($raw, 0, $headerSize);
            $response = substr($raw, $headerSize);
            $responseHeaders = preg_split('/\r\n|\n|\r/', trim($headerText));
        } else {
            $curlError = curl_error($ch);
            http_response_code(502);
            header('Content-Type: application/json; charset=UTF-8');
            echo json_encode(array(
                'success' => false,
                'message' => 'API indisponível em ' . $apiBase . ($curlError ? (' (' . $curlError . ')') : ''),
            ));
            curl_close($ch);
            return true;
        }
        curl_close($ch);
    } else {
        $opts = array(
            'http' => array(
                'method' => $method,
                'header' => implode("\r\n", $headers),
                'content' => $body,
                'ignore_errors' => true,
                'timeout' => 60,
            ),
        );
        $ctx = stream_context_create($opts);
        $response = @file_get_contents($target, false, $ctx);
        if (isset($http_response_header) && is_array($http_response_header)) {
            $responseHeaders = $http_response_header;
            if (isset($http_response_header[0]) && preg_match('{HTTP/\S+\s+(\d+)}', $http_response_header[0], $m)) {
                $statusCode = (int) $m[1];
            }
        }
    }

    if ($response === false) {
        http_response_code(502);
        header('Content-Type: application/json; charset=UTF-8');
        echo json_encode(array(
            'success' => false,
            'message' => 'API indisponível em ' . $apiBase . '.',
        ));
        return true;
    }

    http_response_code($statusCode > 0 ? $statusCode : 502);
    foreach ($responseHeaders as $hdr) {
        if ($hdr === '' || stripos($hdr, 'Transfer-Encoding:') === 0 || stripos($hdr, 'HTTP/') === 0) {
            continue;
        }
        if (stripos($hdr, 'Content-Length:') === 0) {
            continue;
        }
        header($hdr, false);
    }
    echo $response;
    return true;
}

// Proxy de mídia (fotos de produto fora de /bis_painel).
if ($uri === '/bis_media') {
    $apiBase = bis_resolve_api_base();
    if ($apiBase === false) {
        http_response_code(400);
        header('Content-Type: application/json; charset=UTF-8');
        echo json_encode(array(
            'success' => false,
            'message' => 'Servidor BIS não configurado. Salve host e porta em Configurações.',
        ));
        return true;
    }

    $src = isset($_GET['src']) ? trim($_GET['src']) : '';
    if ($src === '' || !preg_match('#^https?://[^\s]+$#i', $src)) {
        http_response_code(400);
        header('Content-Type: application/json; charset=UTF-8');
        echo json_encode(array('success' => false, 'message' => 'URL de mídia inválida.'));
        return true;
    }

    $srcParts = parse_url($src);
    $baseParts = parse_url($apiBase);
    $srcHost = isset($srcParts['host']) ? strtolower($srcParts['host']) : '';
    $baseHost = isset($baseParts['host']) ? strtolower($baseParts['host']) : '';
    if ($srcHost === '' || $srcHost !== $baseHost) {
        http_response_code(403);
        header('Content-Type: application/json; charset=UTF-8');
        echo json_encode(array('success' => false, 'message' => 'Host de mídia não permitido.'));
        return true;
    }

    return bis_proxy_request($src, $apiBase);
}

if ($uri === '/bis_painel' || strpos($uri, '/bis_painel/') === 0) {
    $apiBase = bis_resolve_api_base();
    if ($apiBase === false) {
        http_response_code(400);
        header('Content-Type: application/json; charset=UTF-8');
        echo json_encode(array(
            'success' => false,
            'message' => 'Servidor BIS não configurado. Salve host e porta em Configurações.',
        ));
        return true;
    }

    // Remove bis_api_base da query antes de encaminhar ao ERP.
    $forwardUri = $_SERVER['REQUEST_URI'];
    $parts = parse_url($forwardUri);
    $path = isset($parts['path']) ? $parts['path'] : $uri;
    $query = array();
    if (!empty($parts['query'])) {
        parse_str($parts['query'], $query);
        unset($query['bis_api_base']);
    }
    $forwardUri = $path;
    if (!empty($query)) {
        $forwardUri .= '?' . http_build_query($query);
    }

    $target = $apiBase . $forwardUri;
    return bis_proxy_request($target, $apiBase);
}

// App publicado em /bis_app/ (base-href). Arquivos físicos ficam na raiz do build.
$appBase = '/bis_app';
if ($uri === $appBase || strpos($uri, $appBase . '/') === 0) {
    $uri = substr($uri, strlen($appBase));
    if ($uri === false || $uri === '') {
        $uri = '/';
    }
}

if ($uri === '/' || $uri === '') {
    $uri = '/index.html';
}

$file = __DIR__ . str_replace('/', DIRECTORY_SEPARATOR, $uri);
if (!is_file($file)) {
    // Path URL strategy: deep links (/bis_app/splash, /home, ...) precisam do index.html
    $extMissing = strtolower(pathinfo($uri, PATHINFO_EXTENSION));
    $index = __DIR__ . DIRECTORY_SEPARATOR . 'index.html';
    if ($extMissing === '' && is_file($index)) {
        $file = $index;
    } else {
        http_response_code(404);
        header('Content-Type: text/plain; charset=UTF-8');
        echo 'Not found: ' . $uri;
        return true;
    }
}

$ext = strtolower(pathinfo($file, PATHINFO_EXTENSION));
$types = array(
    'wasm' => 'application/wasm',
    'js' => 'application/javascript',
    'mjs' => 'application/javascript',
    'json' => 'application/json',
    'css' => 'text/css',
    'svg' => 'image/svg+xml',
    'png' => 'image/png',
    'jpg' => 'image/jpeg',
    'jpeg' => 'image/jpeg',
    'ico' => 'image/x-icon',
    'html' => 'text/html; charset=UTF-8',
    'ttf' => 'font/ttf',
    'otf' => 'font/otf',
    'woff' => 'font/woff',
    'woff2' => 'font/woff2',
    'bin' => 'application/octet-stream',
);

$type = isset($types[$ext]) ? $types[$ext] : 'application/octet-stream';
header('Content-Type: ' . $type);
header('Content-Length: ' . filesize($file));
header('Cache-Control: no-cache');

$fp = fopen($file, 'rb');
fpassthru($fp);
fclose($fp);
return true;
