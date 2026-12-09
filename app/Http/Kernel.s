// ============================================================================
//  App\Http\Kernel — the global middleware stack (runs before routing)
// ============================================================================
.include "ingot.inc"

SECTION_CONST
.p2align 3
.globl _app_middleware
_app_middleware:
    .quad _PreventRequestsDuringMaintenance
    .quad _RedirectTrailingSlash
    .quad 0
