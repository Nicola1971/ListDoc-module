/**
 * ListDocModule
 *
 * Documents list/grid
 *
 * @category	module
 * @version     2.0.6
 * @author      Author: Nicola Lambathakis http://www.tattoocms.it/
 * @icon        fa fa-pencil
 * @internal	@modx_category Manager
 * @internal @installset base, sample
 * @lastupdate  19-12-2026
 * @internal    @properties &modTitle=Module Title:;string;Documents List &modicon=Module title icon:;string;fa-pencil &ParentFolder=Parent folder for List documents:;string;0 &DLFilter=DL Filter:;string;;;DocLister filters parameter (optional) &ListItems=Max items in List:;string;100 &dittolevel=Depht:;string;3 &hideFolders=Hide Folders:;menu;yes,no;no &showUnpublished=Show Deleted and Unpublished:;menu;yes,no;yes;;Show Deleted and Unpublished resources &showAddButtons=Show Create Resource Buttons:;menu;yes,no;no;;show header add buttons &showStatusFilter=Show Status Filter:;menu;yes,no;yes;;require Show Deleted and Unpublished YES &DisplayTitle=Display Title in title column:;menu;pagetitle,longtitle,menutitle;pagetitle;;choose which title display in title column &showParent=Show Parent Column:;menu;yes,no;yes &showUser=Show User Column:;menu;createdby,publishedby,editedby,no;createdby &showDate=Show Date Column:;menu;createdon,publishedon,editedon,no;editedon &showDate2=Show Date 2 Column:;menu;createdon,publishedon,editedon,no;no &dateFormat=Date Column Format:;menu;DD MM YYYY,MM DD YYYY,YYYY MM DD;DD MM YYYY &TvColumn=Tv Columns:;string;[+longtitle+],[+menuindex+] &TvSortType=Tv Column Sort type:;string;text,number &ImageTv=Show Image TV:;string;image;;enter image tv name &ShowImageIn=Show image Tv in:;menu;overview,column;overview &tablefields=Overview Tv Fields:;string;[+longtitle+],[+description+],[+introtext+],[+documentTags+] &tableheading=Overview TV headings:;string;Long Title,Description,Introtext,Tags &editInModal=Edit docs in modal:;menu;yes,no;no;;edit and create resources in evo modal window &showMoveButton=Show Move Button:;menu;yes,no;yes;;hides the button to everyone, even if the user has permissions &showAddHere=Show Create Resource here Button:;menu;yes,no;yes;;hides the button to everyone, even if the user has permissions &showDuplicateButton=Show Duplicate Button:;menu;yes,no;yes;;hides the button to everyone, even if the user has permissions &showPublishButton=Show Publish Button:;menu;yes,no;yes;;hides the button to everyone, even if the user has permissions &showDeleteButton=Show Delete Button:;menu;yes,no;yes;;hides the button to everyone, even if the user has permissions &showEmptyTrashButton=Show Empty Trash Button:;menu;yes,no;yes;;hides the button to everyone, even if the user has permissions &confirmTheme=jquery confirm Theme:;menu;modern,light,dark,supervan,material,bootstrap;modern;;theme styles for confim alert windows
 * @license 	http://www.gnu.org/copyleft/gpl.html GNU Public License (GPL)
 * @documentation Requirements: This module requires Evolution 1.4 or later, PHP 7.4 or later (PHP 8.x supported)
 * @documentation Requires snippets: DocLister, DocInfo, If, PhpThumb
 * @documentation https://github.com/Nicola1971/ListDoc-module/
 * @reportissues https://github.com/Nicola1971/ListDoc-module/issues
 */

if(!defined('MODX_BASE_PATH')){die('What are you doing? Get out of here!');}
//lang
// get global language
global $modx, $_lang, $_style;
$_lang  = is_array($_lang ?? null) ? $_lang : array();
$_style = is_array($_style ?? null) ? $_style : array();
//get custom language
$_LDlang = array();
include(MODX_BASE_PATH.'assets/modules/listdoc/lang/english.php');
$managerLanguage = basename((string)($modx->config['manager_language'] ?? 'english'));
if ($managerLanguage !== 'english' && file_exists(MODX_BASE_PATH.'assets/modules/listdoc/lang/' . $managerLanguage . '.php')) {
    include(MODX_BASE_PATH.'assets/modules/listdoc/lang/' . $managerLanguage . '.php');
}

// helper: manager language string (no "Undefined array key" warnings if a key is missing)
$L = function ($key) use ($_lang) {
    return isset($_lang[$key]) ? $_lang[$key] : $key;
};
// helper: escape strings for single-quoted JS strings (handles apostrophes in translations)
// (Evo language strings meant for alert() contain a literal "\n": converted to a space)
$jsEsc = function ($str) {
    $str = str_replace(array('\r\n', '\n', "\r\n", "\r", "\n"), ' ', (string)$str);
    return addslashes($str);
};
// helper: like $jsEsc, for the html content of the jquery-confirm windows ("\n" becomes <br>)
$jsHtml = function ($str) {
    $str = str_replace(array('\r\n', '\n', "\r\n", "\r", "\n"), '<br>', (string)$str);
    return addslashes($str);
};
// helper: escape for HTML attributes/text
$h = function ($str) {
    return htmlspecialchars((string)$str, ENT_QUOTES, 'UTF-8');
};

// Module options (defaults for every property: avoids PHP 8 "Undefined variable" warnings)
$modTitle             = (string)($modTitle ?? 'Documents List');
$modicon              = trim((string)($modicon ?? 'fa-pencil'));
$ParentFolder         = trim((string)($ParentFolder ?? '0'));
$DLFilter             = (string)($DLFilter ?? '');
$ListItems            = (string)($ListItems ?? '100');
$dittolevel           = (string)($dittolevel ?? '3');
$showUnpublished      = trim((string)($showUnpublished ?? 'no'));
$showStatusFilter     = trim((string)($showStatusFilter ?? 'no'));
$showParent           = trim((string)($showParent ?? 'yes'));
$showAddButtons       = trim((string)($showAddButtons ?? 'no'));
$editInModal          = trim((string)($editInModal ?? 'no'));
$showMoveButton       = trim((string)($showMoveButton ?? 'yes'));
$showDuplicateButton  = trim((string)($showDuplicateButton ?? 'yes'));
$showPublishButton    = trim((string)($showPublishButton ?? 'yes'));
$showAddHere          = trim((string)($showAddHere ?? 'yes'));
$showDeleteButton     = trim((string)($showDeleteButton ?? 'yes'));
$showEmptyTrashButton = trim((string)($showEmptyTrashButton ?? 'yes'));
$hideFolders          = trim((string)($hideFolders ?? 'no'));
$DisplayTitle         = trim((string)($DisplayTitle ?? 'pagetitle'));
$showUser             = trim((string)($showUser ?? 'createdby'));
$showDate             = trim((string)($showDate ?? 'editedon'));
$showDate2            = trim((string)($showDate2 ?? 'no'));
$dateFormat           = trim((string)($dateFormat ?? 'DD MM YYYY'));
$ImageTv              = trim((string)($ImageTv ?? ''));
$ShowImageIn          = trim((string)($ShowImageIn ?? 'overview'));
$TvColumn             = (string)($TvColumn ?? '');
$TvSortType           = (string)($TvSortType ?? '');
$tablefields          = (string)($tablefields ?? '[+longtitle+],[+description+],[+introtext+],[+documentTags+]');
$tableheading         = (string)($tableheading ?? 'Long Title,Description,Introtext,Tags');
$confirmTheme         = trim((string)($confirmTheme ?? 'modern'));

if (!in_array($DisplayTitle, array('pagetitle', 'longtitle', 'menutitle'), true)) {
    $DisplayTitle = 'pagetitle';
}
if (!in_array($dateFormat, array('DD MM YYYY', 'MM DD YYYY', 'YYYY MM DD'), true)) {
    $dateFormat = 'DD MM YYYY';
}
$modicon = preg_replace('/[^a-zA-Z0-9_\- ]/', '', $modicon);

// output fragments (always initialized)
$TvTDs              = '';
$thtdfields         = '';
$TvColumnsHeaders   = '';
$ImageTVHead        = '';
$ParentsButtons     = '';
$button_config      = '';
$parentColumnHeader = '';
$dateColHead        = '';
$date2ColHead       = '';
$userColHead        = '';

//config button
$module_id = (int)($_GET['id'] ?? ($_REQUEST['id'] ?? 0));
if($modx->hasPermission('edit_module') && $module_id > 0) {
$button_config = '<a title="' . $h($L("settings_config")) . '" href="index.php?a=108&id='.$module_id.'" class="btn btn-sm btn-secondary" ><i class="fa fa-cog"></i> ' . $L("settings_config") . '</a>';
}
$storageKey = 'ListDocMod' . $module_id;

// Evo 3.5.8+: manager actions that change content (delete, publish, duplicate, empty trash...) require the CSRF token
$csrfToken = function_exists('csrf_token') ? (string)csrf_token() : '';
$tk = ($csrfToken !== '') ? '&_token=' . urlencode($csrfToken) : '';

$manager_theme = (string)($modx->config['manager_theme'] ?? '');

//clean languages for JS strings
$js_actioncomplete = $jsEsc($L("actioncomplete"));
$js_yes            = $jsEsc($L("yes"));
$js_cancel         = $jsEsc($L("cancel"));
$js_confirmTheme   = $jsEsc($confirmTheme);

// builds the jquery-confirm handler for a row action button
// $selector: button class, $action: manager action id, $type: confirm color
$confirmAction = function ($selector, $action, $type, $btnClass, $title, $content, $doneTitle, $icon = 'fa fa-thumbs-o-up') use ($jsEsc, $jsHtml, $js_actioncomplete, $js_yes, $js_cancel, $js_confirmTheme) {
    return '
$("#TableList").on("click", "' . $selector . '", function(event){
    event.preventDefault();
    event.stopPropagation();
    var trID = $(this).closest("tr").attr("id");
    $.confirm({
        escapeKey: "cancel",
        type: "' . $type . '",
        theme: \'' . $js_confirmTheme . '\',
        animateFromElement: false,
        useBootstrap: false,
        animation: "top",
        closeAnimation: "scale",
        icon: "fa fa-question",
        title: \'' . $jsEsc($title) . ' \' + trID,
        content: \'' . $jsHtml($content) . '\',
        buttons: {
            confirm: {
                btnClass: "' . $btnClass . '",
                text: \'' . $js_yes . '\',
                action: function () {
                    $.post("index.php?a=' . (int)$action . '&id=" + trID, ListDocPostData).always(function() {
                        $.alert({
                            useBootstrap: false,
                            animateFromElement: false,
                            type: "green",
                            animation: "top",
                            theme: \'' . $js_confirmTheme . '\',
                            icon: "' . $icon . '",
                            title: \'' . $jsEsc($doneTitle) . ' \' + trID,
                            content: \'' . $js_actioncomplete . '\'
                        });
                        ListDocRefresh();
                    });
                }
            },
            cancel: {
                btnClass: "btn-warning",
                text: \'' . $js_cancel . '\'
            }
        }
    });
});
';
};

$jsOutput = '
<script src="media/script/jquery/jquery.min.js"></script>
<script src="../assets/modules/listdoc/js/moment.min.js"></script>
<script src="../assets/modules/listdoc/js/footable.min.js"></script>
<script src="../assets/modules/listdoc/js/jquery-confirm.min.js"></script>
<script>
    var mouseX;
    var mouseY;
    $(document).mousemove(function(e) {
       mouseX = e.pageX;
       mouseY = e.pageY;
    });
    $(document).on("mousedown", function (e) {
        // If the clicked element is not the menu
        if (!$(e.target).parents(".context-menu").length > 0) {
            // Hide it
            $(".context-menu").hide(100);
        }
    });
    var ListDocToken = "' . $jsEsc($csrfToken) . '";
    var ListDocPostData = ListDocToken !== "" ? {_token: ListDocToken} : {};
    // reload the module and refresh the manager tree (if available)
    function ListDocRefresh() {
        try {
            if (parent.modx && parent.modx.tree && typeof parent.modx.tree.restoreTree === "function") {
                parent.modx.tree.restoreTree();
            }
        } catch (err) {}
        setTimeout(function(){ window.location.reload(); }, 900);
    }
</script>
<script>
';

if ($showUnpublished == 'yes' && $showStatusFilter == 'yes') {
$jsOutput .= 'FooTable.MyFiltering = FooTable.Filtering.extend({
	construct: function(instance){
		this._super(instance);
		this.statuses = [\'"' . $jsEsc($_LDlang["published"]) . '"\',\'"' . $jsEsc($_LDlang["unpublished"]) . '"\',\'"' . $jsEsc($_LDlang["deleted"]) . '"\'];
		this.def = \'' . $jsEsc($_LDlang["all_status"]) . '\';
		this.$status = null;
	},
	$create: function(){
		this._super();
		var self = this,
			$form_grp = $("<div/>", {"class": "form-group"})
				.append($("<label/>", {"class": "sr-only", text: "Status"}))
				.prependTo(self.$form);
		self.$status = $("<select/>", { "class": "form-control" })
			.on("change", {self: self}, self._onStatusDropdownChanged)
			.append($("<option/>", {text: self.def}))
			.appendTo($form_grp);

		$.each(self.statuses, function(i, status){
			self.$status.append($("<option/>").text(status));
		});
	},
	_onStatusDropdownChanged: function(e){
		var self = e.data.self,
			selected = $(this).val();
		if (selected !== self.def){
			self.addFilter("status", selected, ["status"], false, false, true);
		} else {
			self.removeFilter("status");
		}
		self.filter();
	},
	draw: function(){
		this._super();
		var status = this.find("status");
		if (status instanceof FooTable.Filter){
			this.$status.val(status.query.val());
		} else {
			this.$status.val(this.def);
		}
	}
});
FooTable.components.register("filtering", FooTable.MyFiltering);';
}
$jsOutput .= '
jQuery(document).ready(function($){
    // enable the empty trash button only if the tree says the trash is not empty
    try {
        if (!$("#treeMenu_emptytrash", window.parent.document).hasClass("disabled")) {
            $("#emptyTrash").removeClass("btn-secondary disabled").addClass("btn-danger");
        }
    } catch (err) {}
    $("#TableList").footable({
        "paging": {
            "enabled": true,
            "countFormat": "{CP} ' . $jsEsc($_LDlang["of"]) . ' {TP} ' . $jsEsc($_LDlang["pages"]) . ' - ' . $jsEsc($_LDlang["total_rows"]) . ': {TR}"
        },
        "filtering": {
            "enabled": true
        },
        "sorting": {
            "enabled": true
        },
        components: {
            filtering: FooTable.MyFiltering
        }
    });
    $("[data-page-size]").on("click", function(e){
        e.preventDefault();
        var newSize = $(this).data("pageSize");
        FooTable.get("#TableList").pageSize(newSize);
    });
    var activeSizeButton = null;
    try { activeSizeButton = localStorage.getItem("' . $storageKey . '_active_btn"); } catch (err) {}
    if (activeSizeButton) {
        $(activeSizeButton).addClass("active");
    }
    $("button.btn-size").on("click", function(){
        $(this).siblings().removeClass("active");
        $(this).addClass("active");
        try { localStorage.setItem("' . $storageKey . '_active_btn", "#" + $(this).attr("id")); } catch (err) {}
    });
';
$jsOutput .= $confirmAction('.btn-delete',    6,  'red',    'btn-danger',  $L("delete_resource"),    $L("confirm_delete_resource"),  $_LDlang["deleted"]);
$jsOutput .= $confirmAction('.btn-undelete',  63, 'orange', 'btn-success', $L("undelete_resource"),  $L("confirm_undelete"),         $_LDlang["undeleted"]);
$jsOutput .= $confirmAction('.btn-unpublish', 62, 'orange', 'btn-success', $L("unpublish_resource"), $L("confirm_unpublish"),        $L("unpublish_resource"));
$jsOutput .= $confirmAction('.btn-publish',   61, 'orange', 'btn-success', $L("publish_resource"),   $L("confirm_publish"),          $L("publish_resource"));
$jsOutput .= $confirmAction('.btn-duplicate', 94, 'orange', 'btn-success', $L("resource_duplicate"), $L("confirm_duplicate_record"), $L("resource_duplicate"), 'fa fa-clone');
$jsOutput .= '
    $("#emptyTrash").on("click", function(event){
        event.preventDefault();
        if ($(this).hasClass("disabled")) { return; }
        $.confirm({
            escapeKey: "cancel",
            type: "red",
            theme: \'' . $js_confirmTheme . '\',
            animateFromElement: false,
            useBootstrap: false,
            animation: "top",
            closeAnimation: "scale",
            icon: "fa fa-warning",
            title: \'' . $jsEsc($L("empty_recycle_bin")) . '<br/><br/>' . $jsEsc($L("are_you_sure")) . '\',
            content: \'' . $jsHtml($L("confirm_empty_trash")) . '\',
            buttons: {
                confirm: {
                    btnClass: "btn-danger",
                    text: \'' . $js_yes . '\',
                    action: function () {
                        $.post("index.php?a=64", ListDocPostData).always(function() {
                            $.alert({
                                useBootstrap: false,
                                type: "green",
                                animation: "top",
                                theme: \'' . $js_confirmTheme . '\',
                                title: \'' . $jsEsc($L("empty_recycle_bin")) . '\',
                                content: \'' . $js_actioncomplete . '\'
                            });
                            ListDocRefresh();
                        });
                    }
                },
                cancel: {
                    btnClass: "btn-info",
                    text: \'' . $js_cancel . '\'
                }
            }
        });
    });
    $("div#DashboardList").fadeIn();
});
</script>';

$listCss = ($manager_theme == "EvoFLAT") ? 'list_flat.css' : 'list.css';
$cssOutput = '
<link type="text/css" rel="stylesheet" href="media/style/' . $h($manager_theme) . '/style.css">
<link type="text/css" rel="stylesheet" href="../assets/modules/listdoc/css/footable.evo.min.css">
<link type="text/css" rel="stylesheet" href="../assets/modules/listdoc/css/' . $listCss . '">
<link type="text/css" rel="stylesheet" href="../assets/modules/listdoc/css/jquery-confirm.min.css">';

// modal window (Evo 1.4+ modx.popup)
$modalLink = function ($url, $title, $icon, $content, $class = '') use ($jsEsc, $h) {
    return '<a' . ($class !== '' ? ' class="' . $class . '"' : '') . ' title="' . $h($title) . '" style="cursor:pointer" href="javascript:;" onClick="parent.modx.popup({url:\'' . MODX_MANAGER_URL . $url . '\',title1:\'' . $jsEsc($title) . '\',icon:\'' . $icon . '\',iframe:\'iframe\',selector2:\'.tab-page>.container\',position:\'center center\',width:\'80%\',height:\'80%\',wrap:\'body\',hide:0,hover:0,overlay:1,overlayclose:1})">' . $content . '</a>';
};

//Header create resource in parent buttons
if ($showAddButtons == 'yes' && $modx->hasPermission('new_document')) {
$Parents = array_filter(array_map('trim', explode(",", $ParentFolder)), 'strlen');
foreach ($Parents as $Parent){
	$Parent = (int)$Parent;
	if ($Parent !== 0) {
	$ParentT = $modx->getPageInfo($Parent, 0, 'pagetitle');
	$ParentTitle = (is_array($ParentT) && isset($ParentT['pagetitle'])) ? $h($ParentT['pagetitle']) : 'ID ' . $Parent;
	}
	else {
	$ParentTitle = '<i class="fa fa-sitemap"></i> Root';
	}
	if ($editInModal == 'yes') {
	$ParentsButtons .= $modalLink('?a=4&pid=' . $Parent, $L("create_resource_here"), 'fa-file-o', '+ <i class="fa fa-file-o fa-fw"></i> ' . $ParentTitle, 'btn btn-sm btn-success') . ' ';
	}
	else {
	$ParentsButtons .= '<a target="main" href="index.php?a=4&pid=' . $Parent . '" title="' . $h($L("create_resource_here")) . '" class="btn btn-sm btn-success">+ <i class="fa fa-file-o fa-fw"></i> ' . $ParentTitle . '</a> ';
	}
}
}

//get Tv vars Heading Titles from Module configuration (ie: Page Title,Description,Date)
if (trim($tableheading) !== '' && trim($tablefields) !== '') {
    $tharr = array_values(array_filter(array_map('trim', explode(",", $tableheading)), 'strlen'));
    $tdarr = array_values(array_filter(array_map('trim', explode(",", $tablefields)), 'strlen'));
    // PHP 8: array_combine() throws a ValueError if the counts differ, so pair them by index
    foreach ($tdarr as $i => $tdval) {
        $thval = $tharr[$i] ?? str_replace(array('[+','+]'), '', $tdval);
        $thtdfields .= "
        <li><b>" . $h($thval) . "</b>: " . $tdval . "</li>";
    }
}
//get tv columns
if (trim($TvColumn) !== '') {
    $TvColumns = array_values(array_filter(array_map('trim', explode(",", $TvColumn)), 'strlen'));
    $TvTypes   = array_values(array_map('trim', explode(",", $TvSortType)));
    foreach ($TvColumns as $i => $TvTD) {
        $TvType = $TvTypes[$i] ?? 'text';
        if (!in_array($TvType, array('text', 'number', 'date', 'html'), true)) { $TvType = 'text'; }
        $TvTDs .= '<td aria-expanded="false" class="footable-toggle">' . $TvTD . '</td>';
        $TvName = $h(str_replace(array('[+','+]'), '', $TvTD));
        $TvColumnsHeaders .= '<th data-breakpoints="xs" data-type="' . $TvType . '">' . $TvName . '</th> ';
    }
}
//get date format (DocLister PHx "date" modifier uses PHP date(), not strftime)
$DLdate = str_replace(array('DD','MM','YYYY'), array('d','m','Y'), $dateFormat);

////////////Columns
//ID column
$rowTpl = '@CODE: <tr id="[+id+]">
<td aria-expanded="false" class="footable-toggle"> <span class="label label-info">[+id+]</span></td> ';

//Image column
if ($ImageTv != '' && $ShowImageIn == 'column') {
$rowTpl .= '<td aria-expanded="false" class="footable-toggle" ><img class="footable-toggle img-thumbnail-sm" src="../[[phpthumb? &input=`[+'.$ImageTv.'+]` &options=`w=70,h=70,q=60,zc=C`]]" alt="[+title+]"> </td> ';
$ImageTVHead = '<th width="100" data-type="html" data-breakpoints="xs" data-filterable="false" data-sortable="false" style="text-align:center"><i class="icon-imagetv fa fa-2x fa-camera" aria-hidden="true"></i></th> ';
}
//Title column
$rowTpl .= '<td class="footable-toggle"><a target="main" data-title="edit?" class="dataConfirm [[if? &is=`[+published+]:=:0` &then=`unpublished`]] [[if? &is=`[+deleted+]:=:1` &then=`deleted`]] [[if? &is=`[+hidemenu+]:is:1:and:[+published+]:is:1` &then=`notinmenu`]]" href="index.php?a=27&id=[+id+]" title="' . $h($L("edit_resource")) . '">[[if? &is=`[+'.$DisplayTitle.'+]:!empty` &then=`[+'.$DisplayTitle.'+]` &else=`[+title+]`]]</a>[[if? &is=`[+type+]:is:reference` &then=` <i class="weblinkicon fa fa-link"></i>`]]</td> ';

//Parent column	and context menu
if ($showParent == 'yes') {
$rowTpl .= '
<td aria-expanded="false" [[if? &is=`[+parent+]:not:0`&then=`oncontextmenu ="event.preventDefault();$(\'#[+id+]context-menu\').show();$(\'#context-menu\').offset({\'top\':mouseY,\'left\':mouseX})"`]]>
[[if? &is=`[+parent+]:not:0`&then=`<a target="main" href="index.php?a=3&id=[+parent+]&tab=1" title="' . $h($L("view_child_resources_in_container")) . '">[[DocInfo? &docid=`[+parent+]` &field=`pagetitle`]]</a>`]]
<div class="context-menu" id="[+id+]context-menu" style="display:none;z-index:99">
    <ul>
	<li class="parentname">[[DocInfo? &docid=`[+parent+]` &field=`pagetitle`]]</li>
      <li><a target="main" href="index.php?a=3&id=[+parent+]&tab=1"><i class="fa fa-list fa-fw"></i>  ' . $L("view_child_resources_in_container") . '</a></li>';
if($modx->hasPermission('edit_document')) {
$rowTpl .= '<li><a target="main" href="index.php?a=27&id=[+parent+]"><i class="fa fa-pencil-square-o fa-fw"></i>  ' . $L("edit_resource") . '</a></li>
			<li><a target="main" href="index.php?a=4&pid=[+parent+]"><i class="fa fa-file-o fa-fw"></i>  ' . $L("create_resource_here") . '</a></li>
			<li><a target="main" href="index.php?a=72&pid=[+parent+]"><i class="fa fa-link fa-fw"></i>  ' . $L("create_weblink_here") . '</a></li>
	        <li><a target="main" href="index.php?a=56&id=[+parent+]"><i class="fa fa-sort-numeric-asc fa-fw"></i>  ' . $L("sort_menuindex") . '</a></li>';
}
$rowTpl .= '<li><a href="[(site_url)]index.php?id=[+parent+]" target="_blank" title="' . $h($L("preview_resource")) . '"><i class="fa fa-eye"></i>  ' . $L("preview_resource") . '</a></li></ul></div></td>';
$parentColumnHeader = '
<th data-type="text">' . $L("resource_parent") . '</th> ';
}
//TVs columns
$rowTpl .= $TvTDs;

//Status column	(hidden)
$rowTpl .= '
<td aria-expanded="false" class="footable-toggle">
 [[if? &is=`[+deleted+]:=:1` &then=`' . $_LDlang["deleted"] . '` &else=`[[if? &is=`[+published+]:=:1` &then=`' . $_LDlang["published"] . '` &else=`' . $_LDlang["unpublished"] . '`]]`]]
</td>';

//date column headers
$dateHeads = array(
    'createdon'   => $L("page_data_created"),
    'publishedon' => $L("page_data_published"),
    'editedon'    => $L("page_data_edited"),
);

//DATE column
if (isset($dateHeads[$showDate])) {
$rowTpl .= '<td style="white-space: nowrap;" class="footable-toggle text-nowrap">[+' . $showDate . ':date=`' . $DLdate . '`+]</td>';
$dateColHead = '<th data-type="date" data-format-string="' . $dateFormat . '" data-sorted="true" data-direction="DESC" style="width: 1%; text-align:right;">' . $dateHeads[$showDate] . '</th>';
}

//DATE 2 column
if (isset($dateHeads[$showDate2])) {
$rowTpl .= '<td style="white-space: nowrap;" class="footable-toggle text-nowrap">[+' . $showDate2 . ':date=`' . $DLdate . '`+]</td>';
$date2ColHead = '<th data-type="date" data-format-string="' . $dateFormat . '" style="width: 1%; text-align:right;">' . $dateHeads[$showDate2] . '</th>';
}

//USER column
if (in_array($showUser, array('createdby', 'publishedby', 'editedby'), true)) {
$rowTpl .= '<td style="white-space: nowrap" class="footable-toggle text-nowrap">[+user.username.' . $showUser . '+]</td>';
$userColHead = '<th data-type="text">' . $L("user") . '</th>';
}

$rowTpl .= '<td style="text-align: right;" class="actions">';
//Action buttons
if($modx->hasPermission('edit_document')) {
if ($editInModal == 'yes') {
$rowTpl .= $modalLink('?a=27&id=[+id+]&tab=1', $L("edit_resource"), 'fa-pencil-square-o', '<i class="fa fa-external-link"></i>');
}
else {
$rowTpl .= '<a target="main" href="index.php?a=27&id=[+id+]" title="' . $h($L("edit_resource")) . '"><i class="fa fa-pencil-square-o"></i></a>';
}
}
$rowTpl .= '<a href="[(site_url)]index.php?id=[+id+]" target="_blank" title="' . $h($L("preview_resource")) . '"><i class="fa fa-eye"></i></a> ';
if($modx->hasPermission('edit_document')) {
if ($showMoveButton == 'yes') {
$rowTpl .= '<a class="hidden-xs-down" target="main" href="index.php?a=51&id=[+id+]" title="' . $h($L("move_resource")) . '"><i class="fa fa-arrows"></i></a> ';
}
//Duplicate btn
if ($showDuplicateButton == 'yes' && $modx->hasPermission('new_document')) {
$rowTpl .= '<a class="btn-duplicate hidden-xs-down" target="main" href="index.php?a=94' . $tk . '&id=[+id+]" title="' . $h($L("resource_duplicate")) . '"><i class="fa fa-clone"></i></a> ';
}
//Publish btn
if ($showPublishButton == 'yes' && $modx->hasPermission('publish_document')) {
$rowTpl .= '[[if? &is=`[+deleted+]:=:0` &then=`[[if? &is=`[+published+]:=:1` &then=`
<a class="btn-unpublish hidden-xs-down" target="main" href="index.php?a=62' . $tk . '&id=[+id+]" title="' . $h($L("unpublish_resource")) . '"><i class="fa fa-arrow-down"></i></a>
`&else=`
<a class="btn-publish hidden-xs-down" target="main" href="index.php?a=61' . $tk . '&id=[+id+]" title="' . $h($L("publish_resource")) . '"><i class="fa fa-arrow-up"></i></a>
`]]
`&else=`
<span style="opacity:0;" class="hidden-xs-down text-muted" title="publish"><i class="fa fa-arrow-up"></i></span>
`]]
';
}
}
//add resource here btn
if ($showAddHere == 'yes' && $modx->hasPermission('new_document')) {
if ($editInModal == 'yes') {
$rowTpl .= $modalLink('?a=4&pid=[+id+]', $L("create_resource_here"), 'fa-file-o', '<i class="fa fa-file-o"></i>', 'hidden-xs-down');
}
else {
$rowTpl .= '<a class="hidden-xs-down" target="main" href="index.php?a=4&pid=[+id+]" title="' . $h($L("create_resource_here")) . '"><i class="fa fa-file-o"></i></a> ';
}
}
//delete btn
if ($showDeleteButton == 'yes' && $modx->hasPermission('delete_document')) {
$rowTpl .= '[[if? &is=`[+deleted+]:=:0` &then=`
<a class="btn-delete" target="main" href="index.php?a=6' . $tk . '&id=[+id+]" title="' . $h($L("delete_resource")) . '"><i class="fa fa-trash"></i></a>
`&else=`
<a class="btn-undelete" target="main" href="index.php?a=63' . $tk . '&id=[+id+]" title="' . $h($L("undelete_resource")) . '"><i class="fa fa-arrow-circle-o-up"></i></a>
`]]';
}
//overview btn
$rowTpl .= '<span class="footable-toggle" style="margin-left:-4px;" title="' . $h($L("resource_overview")) . '"><i class="footable-toggle fa fa-info"></i></span></td>

<td class="resource-details">';
//image tv
if ($ImageTv != '' && $ShowImageIn == 'overview') {
$rowTpl .= '<div class="float-left" style="margin-right:5px"><img class="img-responsive img-thumbnail" src="../[[phpthumb? &input=`[+'.$ImageTv.'+]` &options=`w=90,h=90,q=60,zc=C`]]" alt="[+title+]"> </div> ';
}
$rowTpl .= '
<div class="text-small">
<ul>
' . $thtdfields . '
</ul>
</div>
</td>
</tr>
';

//DocLister TV list (image tv + overview fields + tv columns, without empty items)
$DocListerTvFields = str_replace(array('[+','+]'), '', $tablefields);
$TvColumnList = str_replace(array('[+','+]'), '', $TvColumn);
$TvFields = implode(',', array_unique(array_filter(array_map('trim', explode(',', $ImageTv . ',' . $DocListerTvFields . ',' . $TvColumnList)), 'strlen')));

// DocLister parameters
// NOTE: $params may already exist in the module scope (module properties), so it must be reset
$params = array();
$params['debug'] = '0';	//enable to debug listing
$params['id'] = 'doclistmod';
$params['parents'] = $ParentFolder;
$params['depth'] = $dittolevel;
if (trim($DLFilter) !== '') {
$params['filters'] = $DLFilter;
}
$params['tpl'] = $rowTpl;
$params['tvPrefix'] = '';
$params['tvList'] = $TvFields;
$params['display'] = $ListItems;
//filters
if ($showUnpublished == 'yes') {
$params['showNoPublish'] = '1';
}
if ($hideFolders == 'yes') {
$params['addWhereList'] = 'isfolder=0';
}
//user extender
$params['extender'] = 'user';
$evoMajorVersion = (int) substr((string)($modx->config['settings_version'] ?? ''), 0, 1);
$params['usertype'] = ($evoMajorVersion >= 3) ? 'users' : 'mgr';
$params['userFields'] = 'createdby,publishedby,editedby';

// run DocLister
$list = (string)$modx->runSnippet('DocLister', $params);

//out module
$output = $jsOutput;

// onManagerMainFrameHeaderHTMLBlock
$evtOut = $modx->invokeEvent('OnManagerMainFrameHeaderHTMLBlock');
$output .= is_array($evtOut) ? implode("\n", $evtOut) : '';

$output .= '
' . $cssOutput . '
<style>
.footable {font-size:1em}
.footable .text-small  {font-size:0.84em}
.footable .btn .caret {
	margin-left: 0;
	display:none /*flat fix*/
}
.footable .input-group .btn-primary {
	padding:9px 12px;
}
.footable .input-group .btn-secondary {
	padding:13px 12px;
}
.btn-refresh {
	padding:7px 10px 6px 10px;
}
</style>

<h1>
	<i class="fa ' . $modicon . '"></i>' . $h($modTitle) . '
</h1>
<div class="buttonConfig" style="position:absolute;top:25px;right:25px;z-index:10;">
' . $button_config . '
</div>
<div class="tab-page">
<div style="position:absolute;top:70px;right:25px; z-index:10;" class="hidden-xs-down">
<button type="button" class="btn btn-sm btn-success btn-refresh" onClick="window.location.reload();" title="' . $h($_LDlang["update"]) . '"><i class="fa fa-refresh" aria-hidden="true"></i></button>
<button type="button" class="btn btn-sm btn-secondary btn-size" id="page-size-5" data-page-size="5">5</button>
<button type="button" class="btn btn-sm btn-secondary btn-size" id="page-size-10" data-page-size="10">10</button>
<button type="button" class="btn btn-sm btn-secondary btn-size" id="page-size-25" data-page-size="25">25</button>
<button type="button" class="btn btn-sm btn-secondary btn-size" id="page-size-50" data-page-size="50">50</button>
<button type="button" class="btn btn-sm btn-secondary btn-size" id="page-size-75" data-page-size="75">75</button>
<button type="button" class="btn btn-sm btn-secondary btn-size" id="page-size-100" data-page-size="100">100</button>
<div style="display:inline-block;margin-left:15px">' . $ParentsButtons . '</div>
</div>
<div style="display:none;" id="DashboardList" class="table-responsive">
<table data-state="true" data-state-key="' . $storageKey . '_state" data-paging-size="10" data-show-toggle="false" data-toggle-column="last" data-toggle-selector=".footable-toggle" data-filter-ignore-case="true" data-filtering="true" data-state-filtering="true" data-filter-exact-match="false" data-filter-dropdown-title="' . $h($L("search_criteria")) . '" data-filter-placeholder="' . $h($L("element_filter_msg")) . '" data-filter-position="right" class="table data" id="TableList">
	<thead>
		<tr>
			<th data-type="number" style="width: 1%">' . $L("id") . '</th>
			' . $ImageTVHead . '
			<th data-type="text">' . $L("resource_title") . '</th>
			' . $parentColumnHeader . '
			' . $TvColumnsHeaders . '
			<th data-visible="false" data-name="status" data-filterable="true" data-type="text">' . $L("page_data_status") . '</th>
			' . $dateColHead . '
			' . $date2ColHead . '
			' . $userColHead . '
			<th data-filterable="false" data-sortable="false" style="width: 1%; text-align:center;">' . $L("mgrlog_action") . '</th>
			<th data-filterable="false" data-sortable="false" data-breakpoints="all"></th>
		</tr>
	</thead>
	<tbody>
' . $list . '
	</tbody>
</table>
</div>';
if ($showEmptyTrashButton == 'yes' && $modx->hasPermission('empty_trash')) {
$trashIcon = $_style['empty_recycle_bin_empty'] ?? '<i class="fa fa-trash"></i>';
$output .= '
<div id="purgeTrash" style="margin-top:10px;margin-right:30px;" class="float-right">
<a id="emptyTrash" class="btn btn-md btn-emptytrash btn-secondary disabled" data-title="' . $h($L("empty_recycle_bin")) . '?" href="index.php?a=64' . $tk . '" title="' . $h($L("empty_recycle_bin")) . '">' . $trashIcon . '</a>
</div>';
}
$output .= '
</div>';

return $output;
