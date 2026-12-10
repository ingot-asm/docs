// ============================================================================
//  App\Http\Kernel — the global middleware stack (runs before routing)
// ============================================================================
.include "ingot.inc"

MIDDLEWARE _PreventRequestsDuringMaintenance
MIDDLEWARE _RedirectTrailingSlash
