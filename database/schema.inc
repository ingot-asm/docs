// ============================================================================
//  database/schema.inc — table shapes shared by the models (any architecture)
//  and the data files in database/tables/.
// ============================================================================

// posts: id, slug, title, author, date, excerpt, body
.equ POST_FIELDS, 7
.equ F_SLUG, 1

// guestbook_entries: name, message, number — each entry owns one fixed slot
.equ GB_MAX_ENTRIES, 50
.equ GB_NFIELDS, 3
//  slot layout: name @0, "#n" @GB_OFF_NUMBER, message @GB_OFF_MESSAGE (NUL-terminated).
//  The validator limits name/message to 40/400 characters = 160/1600 UTF-8 bytes.
.equ GB_SLOT, 2048
.equ GB_NAME_MAX, 160
.equ GB_OFF_NUMBER, 192
.equ GB_OFF_MESSAGE, 224
.equ GB_MSG_MAX, 1600

// users: id, name, email — the layout is the framework's auth contract
// (USER_FIELDS, F_USER_EMAIL in ingot.inc); the rows are database/tables/users.s.
