<?php
declare(strict_types=1);

require_once __DIR__ . '/og.php';

$params = locardo_share_params();

if (!locardo_gd_ready()) {
    locardo_stream_default_png();
    exit;
}

$image = locardo_render_score_card($params['score'], $params['best'], $params['lang']);
if ($image === false) {
    locardo_stream_default_png();
    exit;
}

locardo_output_png($image);
