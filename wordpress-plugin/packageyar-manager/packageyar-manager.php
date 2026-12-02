<?php
/**
 * Plugin Name: PackageYar PRO Manager
 * Description: پنل مدیریت محتوای پکیج‌یار، فایل‌ها و دسترسی سریع به سورس و نسخه‌های برنامه.
 * Version: 0.1.0
 * Author: PackageYar
 * Text Domain: packageyar-manager
 */

if (!defined('ABSPATH')) { exit; }

final class PackageYar_Manager {
    const VERSION = '0.1.0';
    const REST_NS = 'packageyar/v1';
    const REPO = 'karlandir-tech/Packageyar-pro';

    public function __construct() {
        add_action('init', [$this, 'register_content_types']);
        add_action('admin_menu', [$this, 'admin_menu']);
        add_action('rest_api_init', [$this, 'register_routes']);
        add_filter('upload_mimes', [$this, 'allowed_mimes']);
    }

    public function register_content_types() {
        $types = [
            'py_fault' => ['خطاها و کدهای ارور', 'خطا', 'dashicons-warning'],
            'py_repair' => ['راهنمای تعمیر قطعات', 'راهنمای تعمیر', 'dashicons-admin-tools'],
            'py_schematic' => ['شماتیک و نقشه برد', 'شماتیک', 'dashicons-networking'],
            'py_training' => ['آموزش‌های تصویری', 'آموزش', 'dashicons-welcome-learn-more'],
        ];
        foreach ($types as $key => $data) {
            register_post_type($key, [
                'labels' => ['name' => $data[0], 'singular_name' => $data[1], 'add_new_item' => 'افزودن ' . $data[1], 'edit_item' => 'ویرایش ' . $data[1]],
                'public' => false,
                'show_ui' => true,
                'show_in_menu' => 'packageyar-manager',
                'show_in_rest' => true,
                'supports' => ['title', 'editor', 'excerpt', 'thumbnail', 'revisions'],
                'menu_icon' => $data[2],
                'capability_type' => 'post',
                'map_meta_cap' => true,
            ]);
        }
    }

    public function admin_menu() {
        add_menu_page('مدیریت پکیج‌یار', 'پکیج‌یار PRO', 'manage_options', 'packageyar-manager', [$this, 'dashboard'], 'dashicons-hammer', 3);
        add_submenu_page('packageyar-manager', 'فایل‌ها و رسانه‌ها', 'فایل‌ها و رسانه‌ها', 'upload_files', 'upload.php');
        add_submenu_page('packageyar-manager', 'سورس کد و نسخه‌ها', 'سورس کد و APK', 'manage_options', 'packageyar-source', [$this, 'source_page']);
    }

    public function dashboard() {
        if (!current_user_can('manage_options')) { return; }
        $items = [
            ['عنوان', 'py_fault', 'مدیریت بانک خطاها'],
            ['عنوان', 'py_repair', 'راهنمای تعمیر قطعات'],
            ['عنوان', 'py_schematic', 'شماتیک و نقشه برد'],
            ['عنوان', 'py_training', 'آموزش‌های تصویری'],
        ];
        echo '<div class="wrap" dir="rtl"><h1>مدیریت پکیج‌یار PRO</h1><p>محتوای منتشرشده از طریق API در دسترس اپلیکیشن قرار می‌گیرد. ابتدا محتوا را ثبت و پس از بررسی منتشر کنید.</p><div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:14px;max-width:1000px">';
        foreach ($items as $item) {
            $count = wp_count_posts($item[1]);
            $published = $count ? (int)$count->publish : 0;
            $url = admin_url('edit.php?post_type=' . $item[1]);
            echo '<a href="' . esc_url($url) . '" style="display:block;background:#0d192f;color:#f2c668;padding:20px;border:1px solid #d9ae58;border-radius:12px;text-decoration:none"><strong style="font-size:17px">' . esc_html($item[2]) . '</strong><p style="color:#e2e8f2">تعداد منتشرشده: ' . esc_html($published) . '</p><span>ورود به بخش ←</span></a>';
        }
        echo '</div><h2 style="margin-top:28px">فایل‌ها و اتصال اپلیکیشن</h2><p><a class="button button-primary" href="' . esc_url(admin_url('upload.php')) . '">باز کردن کتابخانه فایل‌ها</a> ';
        echo '<a class="button" href="' . esc_url(rest_url(self::REST_NS . '/content')) . '" target="_blank">مشاهده API محتوای منتشرشده</a></p>';
        echo '<p>برای دریافت محتوای تازه در اپ، اتصال اینترنت لازم است؛ نسخه آفلاین محتوای دریافت‌شده روی گوشی نگهداری می‌شود.</p></div>';
    }

    public function source_page() {
        if (!current_user_can('manage_options')) { return; }
        $repo = 'https://github.com/' . self::REPO;
        echo '<div class="wrap" dir="rtl"><h1>سورس کد و نسخه‌های پکیج‌یار</h1><p>سورس اصلی پروژه در GitHub نگهداری می‌شود. برای امنیت، ویرایش مستقیم فایل‌های اجرایی از داخل وردپرس فعال نیست؛ تغییرات باید در مخزن ثبت شوند تا سابقه و امکان بازگشت وجود داشته باشد.</p>';
        echo '<p><a class="button button-primary" target="_blank" rel="noopener" href="' . esc_url($repo) . '">مشاهده سورس کد در GitHub</a> ';
        echo '<a class="button" target="_blank" rel="noopener" href="' . esc_url($repo . '/releases') . '">نسخه‌های منتشرشده و APK</a> ';
        echo '<a class="button" target="_blank" rel="noopener" href="' . esc_url($repo . '/actions') . '">وضعیت ساخت APK</a></p>';
        echo '<hr><h2>نحوه کار</h2><ol><li>فایل‌های آموزشی، تصاویر، PDF و شماتیک را از کتابخانه رسانه وردپرس بارگذاری کنید.</li><li>محتوای خطا، تعمیر، شماتیک یا آموزش را از منوی پکیج‌یار ثبت کنید و فایل رسانه‌ای مربوط را به آن پیوست کنید.</li><li>پس از بررسی، محتوا را منتشر کنید تا از API اپلیکیشن قابل دریافت باشد.</li><li>برای سورس و APK از لینک‌های GitHub بالا استفاده کنید.</li></ol><p><strong>توجه:</strong> دانلود APK فقط زمانی در دسترس است که گردش‌کار ساخت، فایل را به‌عنوان Release منتشر کرده باشد. فایل‌های موقت Actions ممکن است منقضی شوند.</p></div>';
    }

    public function allowed_mimes($mimes) {
        if (current_user_can('manage_options')) {
            $mimes['pdf'] = 'application/pdf';
            $mimes['svg'] = 'image/svg+xml';
            $mimes['json'] = 'application/json';
            $mimes['zip'] = 'application/zip';
        }
        return $mimes;
    }

    public function register_routes() {
        register_rest_route(self::REST_NS, '/content', [
            'methods' => WP_REST_Server::READABLE,
            'callback' => [$this, 'get_content'],
            'permission_callback' => '__return_true',
            'args' => ['type' => ['required' => false, 'sanitize_callback' => 'sanitize_key']],
        ]);
    }

    public function get_content(WP_REST_Request $request) {
        $allowed = ['py_fault', 'py_repair', 'py_schematic', 'py_training'];
        $type = $request->get_param('type');
        $types = $type && in_array($type, $allowed, true) ? [$type] : $allowed;
        $query = new WP_Query(['post_type' => $types, 'post_status' => 'publish', 'posts_per_page' => 100, 'orderby' => 'modified', 'order' => 'DESC']);
        $items = [];
        foreach ($query->posts as $post) {
            $items[] = [
                'id' => (int)$post->ID,
                'type' => $post->post_type,
                'title' => get_the_title($post),
                'summary' => get_the_excerpt($post),
                'content' => apply_filters('the_content', $post->post_content),
                'updated_at' => get_post_modified_time('c', true, $post),
                'image' => get_the_post_thumbnail_url($post, 'full') ?: null,
                'attachments' => $this->attachments($post->ID),
            ];
        }
        return rest_ensure_response(['version' => self::VERSION, 'count' => count($items), 'items' => $items]);
    }

    private function attachments($post_id) {
        $ids = get_posts(['post_type' => 'attachment', 'post_status' => 'inherit', 'posts_per_page' => 20, 'post_parent' => $post_id, 'fields' => 'ids']);
        $files = [];
        foreach ($ids as $id) {
            $files[] = ['id' => (int)$id, 'url' => wp_get_attachment_url($id), 'mime' => get_post_mime_type($id), 'title' => get_the_title($id)];
        }
        return $files;
    }
}

new PackageYar_Manager();
