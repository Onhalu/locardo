<?php
declare(strict_types=1);

require_once __DIR__ . '/og.php';

$params = locardo_share_params();
$score = $params['score'];
$best = $params['best'];
$lang = $params['lang'];

$title = locardo_share_title($score, $lang);
$description = locardo_share_description($score, $best, $lang);
$canonical = locardo_share_url($score, $best, $lang);
$image = locardo_image_url($score, $best, $lang);
$playLabel = locardo_play_label($lang);
$isCrawler = locardo_is_crawler();

header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: public, max-age=300');
header('X-Content-Type-Options: nosniff');
header('X-Robots-Tag: noindex, nofollow');

$safeTitle = locardo_h($title);
$safeDescription = locardo_h($description);
$safeCanonical = locardo_h($canonical);
$safeImage = locardo_h($image);
$safeHome = locardo_h(LOCARDO_HOME);
$safePlay = locardo_h($playLabel);
$safeLang = locardo_h($lang);
$safeLocale = locardo_h(locardo_og_locale($lang));
?>
<!DOCTYPE html>
<html lang="<?= $safeLang ?>">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><?= $safeTitle ?></title>
  <meta name="description" content="<?= $safeDescription ?>">
  <meta name="robots" content="noindex, nofollow">

  <meta property="og:type" content="website">
  <meta property="og:url" content="<?= $safeCanonical ?>">
  <meta property="og:title" content="<?= $safeTitle ?>">
  <meta property="og:description" content="<?= $safeDescription ?>">
  <meta property="og:image" content="<?= $safeImage ?>">
  <meta property="og:image:width" content="1200">
  <meta property="og:image:height" content="630">
  <meta property="og:image:type" content="image/png">
  <meta property="og:locale" content="<?= $safeLocale ?>">
  <meta property="og:site_name" content="Locardo">

  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="<?= $safeTitle ?>">
  <meta name="twitter:description" content="<?= $safeDescription ?>">
  <meta name="twitter:image" content="<?= $safeImage ?>">

  <link rel="canonical" href="<?= $safeCanonical ?>">
  <style>
    html, body {
      margin: 0;
      min-height: 100%;
      background: #F3EFE5;
      color: #35483C;
      font-family: system-ui, sans-serif;
    }
    main {
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      gap: 20px;
      padding: 32px 20px;
      text-align: center;
    }
    h1 { font-size: 28px; margin: 0; }
    p { margin: 0; max-width: 36rem; line-height: 1.45; }
    a.play {
      display: inline-block;
      background: #35483C;
      color: #F3EFE5;
      text-decoration: none;
      font-weight: 700;
      padding: 12px 22px;
      border-radius: 999px;
    }
  </style>
<?php if (!$isCrawler): ?>
  <noscript>
    <meta http-equiv="refresh" content="0;url=<?= $safeHome ?>">
  </noscript>
  <script>
    window.location.replace(<?= json_encode(LOCARDO_HOME, JSON_UNESCAPED_SLASHES) ?>);
  </script>
<?php endif; ?>
</head>
<body>
  <main>
    <h1><?= $safeTitle ?></h1>
    <p><?= $safeDescription ?></p>
    <a class="play" href="<?= $safeHome ?>"><?= $safePlay ?></a>
  </main>
</body>
</html>
