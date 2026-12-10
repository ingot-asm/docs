// ============================================================================
//  App\Http\Controllers\ApiController — JSON responses
// ============================================================================
.include "ingot.inc"

// GET /api/posts   — PostResource::collection(Post::all())
FN _ApiController_posts
    ENTER
    bl _http_response_json
    LA x0, j_data_open
    bl _http_echo_cstr
    bl _Post_all
    mov x19, x0
    ldr x20, [x19, #COLL_COUNT]
    ldr x21, [x19, #COLL_ROWS]
    ldr x22, [x19, #COLL_NFIELDS]
    mov x23, #0
1:  cmp x23, x20
    b.hs 3f
    cbz x23, 2f
    LSTR x0, ","
    bl _http_echo_cstr
2:  mul x9, x23, x22
    add x24, x21, x9, lsl #3        // row
    LA x0, j_id
    bl _http_echo_cstr
    ldr x0, [x24, #0]
    bl _http_echo_cstr
    LA x0, j_slug
    bl _http_echo_cstr
    ldr x0, [x24, #8]
    bl _http_echo_json_cstr
    LA x0, j_title
    bl _http_echo_cstr
    ldr x0, [x24, #16]
    bl _http_echo_json_cstr
    LA x0, j_author
    bl _http_echo_cstr
    ldr x0, [x24, #24]
    bl _http_echo_json_cstr
    LA x0, j_date
    bl _http_echo_cstr
    ldr x0, [x24, #32]
    bl _http_echo_json_cstr
    LA x0, j_url
    bl _http_echo_cstr
    ldr x0, [x24, #8]
    bl _http_echo_cstr
    LA x0, j_obj_close
    bl _http_echo_cstr
    add x23, x23, #1
    b 1b
3:  LA x0, j_meta
    bl _http_echo_cstr
    mov x0, x20
    bl _http_echo_uint
    LSTR x0, "}}"
    bl _http_echo_cstr
    LEAVE

// GET /api/status
FN _ApiController_status
    ENTER
    bl _http_response_json
    LA x0, j_status_app
    bl _http_echo_cstr
    LSTR x0, "APP_NAME"
    LSTR x1, "Ingot"
    bl _dotenv_env_or
    bl _http_echo_json
    LA x0, j_status_rest
    bl _http_echo_cstr
    LA x0, _platform_os
    bl _http_echo_json_cstr
    LA x0, j_status_php
    bl _http_echo_cstr
    LDG x0, _foundation_requests_served
    add x0, x0, #1
    bl _http_echo_uint
    LA x0, j_status_uptime
    bl _http_echo_cstr
    mov x0, #0
    bl _time
    LDG x9, _foundation_boot_time
    sub x0, x0, x9
    bl _http_echo_uint
    LA x0, j_status_routes
    bl _http_echo_cstr
    bl _routing_route_count                 // the routes the app registered
    bl _http_echo_uint
    LSTR x0, "}"
    bl _http_echo_cstr
    LEAVE

SECTION_CSTRING
j_data_open:     .asciz "{\"data\":["
j_id:            .asciz "{\"id\":"
j_slug:          .asciz ",\"slug\":"
j_title:         .asciz ",\"title\":"
j_author:        .asciz ",\"author\":"
j_date:          .asciz ",\"published\":"
j_url:           .asciz ",\"url\":\"/posts/"
j_obj_close:     .asciz "\"}"
j_meta:          .asciz "],\"meta\":{\"count\":"
j_status_app:    .asciz "{\"app\":"
j_status_rest:   .asciz ",\"framework\":\"Ingot\",\"version\":\"1.0.0\",\"arch\":\"arm64\",\"os\":"
j_status_php:    .asciz ",\"php\":null,\"requests\":"
j_status_uptime: .asciz ",\"uptime_seconds\":"
j_status_routes: .asciz ",\"routes\":"
