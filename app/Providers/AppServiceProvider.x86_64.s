# ============================================================================
#  App\Providers\AppServiceProvider — bootstrap any application services.
#  Called once by the framework before the server starts.
# ============================================================================
.include "ingot.inc"

SERVICE_PROVIDER _AppServiceProvider_boot

FN _AppServiceProvider_boot
    sub rsp, 8
    call _GuestbookEntry_boot
    add rsp, 8
    ret
