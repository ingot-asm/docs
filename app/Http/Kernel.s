// ============================================================================
//  App\Http\Kernel — the global middleware stack (runs before routing)
// ============================================================================
.include "ingot.inc"

MIDDLEWARE _http_PreventRequestsDuringMaintenance
MIDDLEWARE _http_RedirectTrailingSlash
