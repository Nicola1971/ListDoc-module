/**
 * Tree2ListDocConnect
 *
 * Open ListDoc Module on tree resource click, hide child documents and change the icon
 *
 * @category	plugin
 * @version     0.3
 * @author      Author: Nicola Lambathakis http://www.tattoocms.it/
 * @internal	@modx_category Manager
 * @internal    @events OnManagerNodePrerender
 * @internal    @properties &ListDocModID=ListDoc Module ID:;string;18 &ListDocResourceID=Resource ID (folder) connected to ListDoc Module:;string;2 &ResourceIcon=Custom resource icon:;string;fa fa-bars;;optional &ResourceIconFolder=Custom resource folder icon:;string;fa fa-bars;;optional &ResourceIconFolderOpen=Custom resource folder open icon:;string;fa fa-bars;;optional &showChildren=Show Children resources:;menu;1,0;0
 * @license 	http://www.gnu.org/copyleft/gpl.html GNU Public License (GPL)
 * @internal    @installset base
 * @internal    @disabled 1
 * @lastupdate  19-12-2026
 */

// Tree2ListDocConnect is based on TreeCollections

if(!defined('MODX_BASE_PATH')){die('What are you doing? Get out of here!');}

$e = &$modx->Event;
if ($e->name !== 'OnManagerNodePrerender' || !isset($ph) || !is_array($ph)) {
    return;
}

// defaults (avoids PHP 8 "Undefined variable" warnings)
$ListDocModID           = (int)($ListDocModID ?? 0);
$ListDocResourceID      = (int)($ListDocResourceID ?? 0);
$showChildren           = ((string)($showChildren ?? '0') === '1') ? '1' : '0';
// only safe characters for css classes
$iconClass = function ($value) {
    $value = trim((string)$value);
    $value = preg_replace('/[^a-zA-Z0-9_\- ]/', '', $value);
    return $value !== '' ? $value : 'fa fa-bars';
};
$ResourceIcon           = $iconClass($ResourceIcon ?? '');
$ResourceIconFolder     = $iconClass($ResourceIconFolder ?? '');
$ResourceIconFolderOpen = $iconClass($ResourceIconFolderOpen ?? '');

if ($ListDocModID > 0 && $ListDocResourceID > 0 && (int)($ph['id'] ?? 0) === $ListDocResourceID) {
    // NOTE: single quotes are required, the tree puts these values inside double-quoted html attributes
    $ph['icon'] = "<i class='" . $ResourceIcon . "'></i>";
    $ph['icon_folder_open'] = "<i class='" . $ResourceIconFolderOpen . "'></i>";
    $ph['icon_folder_close'] = "<i class='" . $ResourceIconFolder . "'></i>";
    $ph['showChildren'] = $showChildren;
    // Evo 3.5.8+: running a module (a=112) requires the manager CSRF token
    $tokenParam = function_exists('csrf_token') ? '&_token=' . urlencode((string)csrf_token()) : '';
    $ph['tree_page_click'] = 'index.php?a=112' . $tokenParam . '&id=' . $ListDocModID;
}
$e->output(serialize($ph));
