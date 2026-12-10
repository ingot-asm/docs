// ============================================================================
//  App\Http\Controllers\PageController
// ============================================================================
.include "ingot.inc"

// GET /about
FN _PageController_about
    ENTER
    mov x0, #0
    bl _time
    LDG x9, _foundation_boot_time
    sub x1, x0, x9
    LSTR x0, "uptime"
    bl _view_with_uint
    LDG x1, _foundation_requests_served
    add x1, x1, #1
    LSTR x0, "requests"
    bl _view_with_uint
    VIEW "about"
    LEAVE

// GET /hello/{name}   — public function hello(string $name)
FN _PageController_hello
    ENTER
    mov x2, x1
    mov x1, x0
    LSTR x0, "name"
    bl _view_with
    VIEW "hello"
    LEAVE

// PUT|PATCH|DELETE /spoof — answers with the method the router saw, so a
// POST form with @method('PUT') shows method spoofing at work
FN _PageController_spoof
    ENTER
    LSTR x0, "text/plain; charset=UTF-8"
    bl _http_response_type
    LSTR x0, "Method: "
    bl _http_echo_cstr
    TLDG x0, T_req_method
    TLDG x1, T_req_method_len
    bl _http_echo
    LSTR x0, "\n"
    bl _http_echo_cstr
    LEAVE

// GET /templates — the template showcase (resources/views/templates.blade.html)
FN _PageController_templates
    ENTER
    bl _Post_all
    mov x1, x0
    LSTR x0, "posts"
    bl _view_with_collection
    VIEW "templates"
    LEAVE

// POST /templates — validates the showcase form and redirects back:
//   $request->validate(['name' => 'required|max:20', 'email' => 'required|email',
//                       'plan' => 'required|in:hobby,team']);
//   return redirect('/templates#forms', 303)->with('status', '...');
// Nothing is stored; a failure redirects back with $errors and old().
FN _PageController_templatesForm
    ENTER
    LA x0, l_showcase_rules
    bl _validation_validate
    cbz x0, 9f
    LSTR x0, "status"
    LSTR x1, "Validation passed. (The showcase stores nothing.)"
    bl _session_flash_cstr
    LSTR x0, "/templates#forms"
    mov x1, #16
    mov x2, #303
    bl _http_redirect
9:  LEAVE

SECTION_CSTRING
sf_name:  .asciz "name"
sr_name:  .asciz "required|max:20"
sf_email: .asciz "email"
sr_email: .asciz "required|email"
sf_plan:  .asciz "plan"
sr_plan:  .asciz "required|in:hobby,team"
SECTION_CONST
.p2align 3
l_showcase_rules: .quad sf_name, sr_name, sf_email, sr_email, sf_plan, sr_plan, 0
