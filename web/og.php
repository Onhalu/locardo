<?php
declare(strict_types=1);

/**
 * Shared helpers for Locardo Open Graph share pages and result cards.
 * Direct requests are rejected so this include is never served as a page.
 */
if (basename((string) ($_SERVER['SCRIPT_FILENAME'] ?? '')) === 'og.php') {
    http_response_code(404);
    header('Content-Type: text/plain; charset=UTF-8');
    echo 'Not found';
    exit;
}

const LOCARDO_ORIGIN = 'https://locardo.limitlessdreams.cz';
const LOCARDO_HOME = 'https://locardo.limitlessdreams.cz/';
const LOCARDO_SCORE_MAX = 9999;

function locardo_h(string $value): string
{
    return htmlspecialchars($value, ENT_QUOTES, 'UTF-8');
}

function locardo_query_value(string $key): ?string
{
    if (!isset($_GET[$key]) || is_array($_GET[$key])) {
        return null;
    }
    return (string) $_GET[$key];
}

function locardo_parse_int(?string $raw, int $min, int $max): ?int
{
    if ($raw === null || $raw === '') {
        return null;
    }
    if (!preg_match('/^-?\d+$/', $raw)) {
        return null;
    }
    $value = (int) $raw;
    if ($value < $min) {
        return $min;
    }
    if ($value > $max) {
        return $max;
    }
    return $value;
}

/**
 * @return array{score:int,best:?int,lang:string}
 */
function locardo_share_params(): array
{
    $score = locardo_parse_int(locardo_query_value('score'), 0, LOCARDO_SCORE_MAX);
    $best = locardo_parse_int(locardo_query_value('best'), 0, LOCARDO_SCORE_MAX);
    $langRaw = strtolower((string) (locardo_query_value('lang') ?? 'cs'));
    $lang = in_array($langRaw, ['cs', 'en', 'de'], true) ? $langRaw : 'cs';

    return [
        'score' => $score ?? 0,
        'best' => $best,
        'lang' => $lang,
    ];
}

function locardo_cs_plural_index(int $n): string
{
    $mod100 = $n % 100;
    $mod10 = $n % 10;
    if ($n === 1) {
        return 'one';
    }
    if ($mod10 >= 2 && $mod10 <= 4 && ($mod100 < 12 || $mod100 > 14)) {
        return 'few';
    }
    return 'many';
}

function locardo_share_query(int $score, ?int $best, string $lang): string
{
    $params = [
        'score' => (string) $score,
        'lang' => $lang,
    ];
    if ($best !== null) {
        $params = [
            'score' => (string) $score,
            'best' => (string) $best,
            'lang' => $lang,
        ];
    }
    return http_build_query($params, '', '&', PHP_QUERY_RFC3986);
}

function locardo_share_url(int $score, ?int $best, string $lang): string
{
    return LOCARDO_ORIGIN . '/share.php?' . locardo_share_query($score, $best, $lang);
}

function locardo_image_url(int $score, ?int $best, string $lang): string
{
    return LOCARDO_ORIGIN . '/og-image.php?' . locardo_share_query($score, $best, $lang);
}

function locardo_og_locale(string $lang): string
{
    return match ($lang) {
        'en' => 'en_US',
        'de' => 'de_DE',
        default => 'cs_CZ',
    };
}

function locardo_share_title(int $score, string $lang): string
{
    if ($lang === 'en') {
        $noun = $score === 1 ? 'correct route' : 'correct routes';
        return 'Locardo: I got ' . $score . ' ' . $noun . ' in a row!';
    }
    if ($lang === 'de') {
        $noun = $score === 1 ? 'richtige Route' : 'richtige Routen';
        return 'Locardo: Ich habe ' . $score . ' ' . $noun . ' in Folge geschafft!';
    }

    $phrase = match (locardo_cs_plural_index($score)) {
        'one' => $score . ' správnou trasu',
        'few' => $score . ' správné trasy',
        default => $score . ' správných tras',
    };
    return 'Locardo: Dal(a) jsem ' . $phrase . ' v řadě!';
}

function locardo_share_description(int $score, ?int $best, string $lang): string
{
    $showBest = $best !== null && $best > $score;
    if ($lang === 'en') {
        if ($showBest) {
            return 'My best is ' . $best . '. Can you beat me in this hiking card game about places in Czechia?';
        }
        return 'Can you beat me in this hiking card game about places in Czechia?';
    }
    if ($lang === 'de') {
        if ($showBest) {
            return 'Mein Rekord ist ' . $best . '. Schaffst du mehr in diesem Wander-Kartenspiel über Orte in Tschechien?';
        }
        return 'Schaffst du mehr in diesem Wander-Kartenspiel über Orte in Tschechien?';
    }
    if ($showBest) {
        return 'Můj rekord je ' . $best . '. Zvládneš mě překonat v turistické hře o místech v Česku?';
    }
    return 'Zvládneš mě překonat v turistické hře o místech v Česku?';
}

function locardo_score_label(int $score, string $lang): string
{
    if ($lang === 'en') {
        return $score === 1 ? 'correct route in a row' : 'correct routes in a row';
    }
    if ($lang === 'de') {
        return $score === 1 ? 'richtige Route in Folge' : 'richtige Routen in Folge';
    }
    return match (locardo_cs_plural_index($score)) {
        'one' => 'správná trasa v řadě',
        'few' => 'správné trasy v řadě',
        default => 'správných tras v řadě',
    };
}

function locardo_record_label(?int $best, string $lang): ?string
{
    if ($best === null) {
        return null;
    }
    return match ($lang) {
        'en' => 'Best: ' . $best,
        'de' => 'Rekord: ' . $best,
        default => 'Rekord: ' . $best,
    };
}

function locardo_play_label(string $lang): string
{
    return match ($lang) {
        'en' => 'Play Locardo',
        'de' => 'Locardo spielen',
        default => 'Hrát Locardo',
    };
}

function locardo_is_crawler(): bool
{
    $ua = strtolower((string) ($_SERVER['HTTP_USER_AGENT'] ?? ''));
    if ($ua === '') {
        return false;
    }
    $needles = [
        'facebookexternalhit',
        'facebot',
        'twitterbot',
        'linkedinbot',
        'slackbot',
        'whatsapp',
        'telegrambot',
        'discordbot',
        'pinterest',
        'redditbot',
        'embedly',
        'quora link preview',
        'vkshare',
        'skypeuripreview',
    ];
    foreach ($needles as $needle) {
        if (str_contains($ua, $needle)) {
            return true;
        }
    }
    return false;
}

function locardo_font_path(string $weight): ?string
{
    $file = $weight === 'bold' ? 'Onest-Bold.ttf' : 'Onest-Regular.ttf';
    $candidates = [
        __DIR__ . '/fonts/' . $file,
        __DIR__ . '/assets/assets/fonts/Onest[wght].ttf',
    ];
    foreach ($candidates as $path) {
        if (is_readable($path)) {
            return $path;
        }
    }
    return null;
}

function locardo_logo_path(string $variant = 'full'): ?string
{
    $candidates = $variant === 'card'
        ? [
            __DIR__ . '/og-logo-card.png',
            __DIR__ . '/og-logo.png',
            __DIR__ . '/assets/assets/logo/locardo_logo.png',
            dirname(__DIR__) . '/assets/logo/locardo_logo.png',
        ]
        : [
            __DIR__ . '/og-logo.png',
            __DIR__ . '/assets/assets/logo/locardo_logo.png',
            dirname(__DIR__) . '/assets/logo/locardo_logo.png',
        ];
    foreach ($candidates as $path) {
        if (is_readable($path)) {
            return $path;
        }
    }
    return null;
}

function locardo_gd_ready(): bool
{
    return extension_loaded('gd')
        && function_exists('imagecreatetruecolor')
        && function_exists('imagettftext')
        && function_exists('imagettfbbox')
        && locardo_font_path('bold') !== null
        && locardo_font_path('regular') !== null;
}

function locardo_stream_default_png(): void
{
    $path = __DIR__ . '/og-default.png';
    header('Content-Type: image/png');
    header('Cache-Control: public, max-age=86400');
    header('X-Content-Type-Options: nosniff');
    if (is_readable($path)) {
        header('Content-Length: ' . (string) filesize($path));
        readfile($path);
        return;
    }
    http_response_code(200);
    // 1×1 cream PNG so crawlers never receive a 500 or HTML body.
    echo base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==');
}

/**
 * @return array{0:int,1:int,2:int}
 */
function locardo_rgb(string $hex): array
{
    $hex = ltrim($hex, '#');
    return [
        hexdec(substr($hex, 0, 2)),
        hexdec(substr($hex, 2, 2)),
        hexdec(substr($hex, 4, 2)),
    ];
}

function locardo_color($im, string $hex): int
{
    [$r, $g, $b] = locardo_rgb($hex);
    $color = imagecolorallocate($im, $r, $g, $b);
    return $color === false ? 0 : $color;
}

function locardo_text_width(string $font, float $size, string $text): int
{
    $box = imagettfbbox($size, 0, $font, $text);
    if ($box === false) {
        return 0;
    }
    return (int) abs($box[2] - $box[0]);
}

function locardo_draw_text($im, string $font, float $size, int $x, int $baseline, int $color, string $text): void
{
    imagettftext($im, $size, 0, $x, $baseline, $color, $font, $text);
}

function locardo_draw_centered($im, string $font, float $size, int $cx, int $baseline, int $color, string $text): void
{
    $width = locardo_text_width($font, $size, $text);
    locardo_draw_text($im, $font, $size, (int) round($cx - $width / 2), $baseline, $color, $text);
}

function locardo_filled_rounded_rect($im, int $x1, int $y1, int $x2, int $y2, int $radius, int $color): void
{
    $radius = max(0, min($radius, (int) floor(min($x2 - $x1, $y2 - $y1) / 2)));
    imagefilledrectangle($im, $x1 + $radius, $y1, $x2 - $radius, $y2, $color);
    imagefilledrectangle($im, $x1, $y1 + $radius, $x2, $y2 - $radius, $color);
    imagefilledellipse($im, $x1 + $radius, $y1 + $radius, $radius * 2, $radius * 2, $color);
    imagefilledellipse($im, $x2 - $radius, $y1 + $radius, $radius * 2, $radius * 2, $color);
    imagefilledellipse($im, $x1 + $radius, $y2 - $radius, $radius * 2, $radius * 2, $color);
    imagefilledellipse($im, $x2 - $radius, $y2 - $radius, $radius * 2, $radius * 2, $color);
}

function locardo_rounded_card($im, int $x1, int $y1, int $x2, int $y2, int $radius, int $fill, int $border, int $borderWidth): void
{
    locardo_filled_rounded_rect($im, $x1, $y1, $x2, $y2, $radius, $border);
    locardo_filled_rounded_rect(
        $im,
        $x1 + $borderWidth,
        $y1 + $borderWidth,
        $x2 - $borderWidth,
        $y2 - $borderWidth,
        max(0, $radius - $borderWidth),
        $fill
    );
}

function locardo_paste_logo($im, int $dstX, int $dstY, int $dstW, int $dstH, string $variant = 'full'): void
{
    $path = locardo_logo_path($variant);
    if ($path === null || !function_exists('imagecreatefrompng')) {
        return;
    }
    $logo = @imagecreatefrompng($path);
    if ($logo === false) {
        return;
    }
    imagealphablending($logo, true);
    imagesavealpha($logo, true);
    $srcW = imagesx($logo);
    $srcH = imagesy($logo);
    imagecopyresampled($im, $logo, $dstX, $dstY, 0, 0, $dstW, $dstH, $srcW, $srcH);
    imagedestroy($logo);
}

/**
 * @return array{0:int,1:int} drawn width and height
 */
function locardo_paste_logo_in_box($im, int $x, int $y, int $maxW, int $maxH, string $variant = 'full', string $align = 'center'): array
{
    $path = locardo_logo_path($variant);
    if ($path === null) {
        return [0, 0];
    }
    $size = @getimagesize($path);
    if ($size === false || $size[0] < 1 || $size[1] < 1) {
        return [0, 0];
    }
    $scale = min($maxW / $size[0], $maxH / $size[1]);
    $dstW = max(1, (int) round($size[0] * $scale));
    $dstH = max(1, (int) round($size[1] * $scale));
    $dstX = $align === 'left' ? $x : (int) round($x + ($maxW - $dstW) / 2);
    $dstY = (int) round($y + ($maxH - $dstH) / 2);
    locardo_paste_logo($im, $dstX, $dstY, $dstW, $dstH, $variant);
    return [$dstW, $dstH];
}

function locardo_paste_logo_fit($im, int $cx, int $top, int $maxW, int $maxH, string $variant = 'full'): int
{
    [, $dstH] = locardo_paste_logo_in_box(
        $im,
        (int) round($cx - $maxW / 2),
        $top,
        $maxW,
        $maxH,
        $variant
    );
    return $dstH;
}

function locardo_new_canvas()
{
    $im = imagecreatetruecolor(1200, 630);
    if ($im === false) {
        return false;
    }
    imagealphablending($im, true);
    imagesavealpha($im, true);
    $cream = locardo_color($im, 'F3EFE5');
    imagefilledrectangle($im, 0, 0, 1199, 629, $cream);
    return $im;
}

/**
 * @return resource|\GdImage|false
 */
function locardo_render_default_card()
{
    $im = locardo_new_canvas();
    if ($im === false) {
        return false;
    }
    $bold = locardo_font_path('bold');
    $regular = locardo_font_path('regular');
    if ($bold === null || $regular === null) {
        imagedestroy($im);
        return false;
    }

    $forest = locardo_color($im, '35483C');
    $neutral = locardo_color($im, 'FAF8F2');
    $sage = locardo_color($im, '9C9A7B');
    $bark = locardo_color($im, '756653');

    locardo_rounded_card($im, 36, 36, 1164, 594, 42, $neutral, $forest, 10);

    locardo_rounded_card($im, 78, 128, 412, 478, 28, $neutral, $forest, 8);
    locardo_paste_logo_in_box($im, 92, 146, 306, 314, 'card');

    $logoH = locardo_paste_logo_fit($im, 760, 78, 420, 300, 'full');
    $taglineY = 78 + $logoH + 48;
    locardo_draw_centered($im, $regular, 28, 760, $taglineY, $forest, 'Objevuj česká místa');
    locardo_draw_centered(
        $im,
        $regular,
        20,
        760,
        $taglineY + 42,
        $bark,
        'Seřaď je podle polohy a nadmořské výšky.'
    );
    locardo_draw_centered(
        $im,
        $regular,
        18,
        600,
        548,
        $sage,
        'locardo.limitlessdreams.cz  •  Vyšlápni.cz'
    );

    return $im;
}

/**
 * @return resource|\GdImage|false
 */
function locardo_render_score_card(int $score, ?int $best, string $lang)
{
    $im = locardo_new_canvas();
    if ($im === false) {
        return false;
    }
    $bold = locardo_font_path('bold');
    $regular = locardo_font_path('regular');
    if ($bold === null || $regular === null) {
        imagedestroy($im);
        return false;
    }

    $forest = locardo_color($im, '35483C');
    $neutral = locardo_color($im, 'FAF8F2');
    $sage = locardo_color($im, '9C9A7B');
    $bark = locardo_color($im, '756653');
    $terracotta = locardo_color($im, 'C85A3A');
    $cream = locardo_color($im, 'F3EFE5');
    $white = locardo_color($im, 'FAF8F2');

    locardo_rounded_card($im, 36, 36, 1164, 594, 42, $neutral, $forest, 10);
    locardo_filled_rounded_rect($im, 56, 56, 1144, 148, 28, $forest);
    imagefilledrectangle($im, 56, 110, 1144, 148, $forest);

    locardo_paste_logo_in_box($im, 74, 64, 86, 76, 'card', 'left');
    locardo_draw_text($im, $bold, 32, 172, 118, $white, 'LOCARDO');

    $scoreText = (string) $score;
    $scoreSize = $score >= 1000 ? 120.0 : 148.0;
    locardo_draw_centered($im, $bold, $scoreSize, 600, 340, $forest, $scoreText);
    locardo_draw_centered($im, $regular, 30, 600, 400, $bark, locardo_score_label($score, $lang));

    $record = locardo_record_label($best, $lang);
    if ($record !== null) {
        $badgeW = locardo_text_width($bold, 22, $record) + 48;
        $badgeX1 = (int) round(600 - $badgeW / 2);
        $badgeX2 = $badgeX1 + $badgeW;
        locardo_filled_rounded_rect($im, $badgeX1, 428, $badgeX2, 478, 24, $terracotta);
        locardo_draw_centered($im, $bold, 22, 600, 462, $cream, $record);
    }

    locardo_draw_centered(
        $im,
        $regular,
        18,
        600,
        548,
        $sage,
        'locardo.limitlessdreams.cz  •  Vyšlápni.cz'
    );

    return $im;
}

function locardo_output_png($im): void
{
    header('Content-Type: image/png');
    header('Cache-Control: public, max-age=86400');
    header('X-Content-Type-Options: nosniff');
    imagepng($im, null, 6);
    imagedestroy($im);
}
