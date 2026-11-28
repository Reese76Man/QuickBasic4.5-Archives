DECLARE SUB GETTEXT (x%, y%, t$, stp%)
DEFLNG A-Z
DEF SEG = &HB800
g$ = COMMAND$
IF g$ = "" THEN
        PRINT : PRINT "File Editor v1.0 - Tronix Developers 1997"
        PRINT "Usage: HEX [FILENAME]": PRINT : END
END IF

OPEN g$ FOR BINARY AS 1: IF LOF(1) = 0 THEN CLOSE 1: KILL g$: END
SCREEN 0: CLS
COLOR 11, 0: LOCATE 8, 34, 0: PRINT "           Tronix Developers '97 File Edit v1.0"
LOCATE 9, 34: PRINT "           Programmed by: Corey Badeaux"
COLOR 1, 0: LOCATE 8, 1: PRINT STRING$(32, "="); "| Section: |"
LOCATE 7, 33: PRINT STRING$(48, "=")
LOCATE 11, 1: PRINT STRING$(80, "=")
LOCATE 13, 1: PRINT STRING$(80, "=")
LOCATE 17, 1: PRINT STRING$(80, "=")
LOCATE 9, 1: PRINT "Length:               |                    |"
LOCATE 10, 1: PRINT "Filename:             |                    |Mode:"
LOCATE 12, 1: PRINT "Byte:              Position:            Total Position:                     "
COLOR 12: LOCATE 9, 10: PRINT LOF(1)
          LOCATE 10, 11: PRINT g$
LOCATE 14, 1: PRINT "(+) - Go Ahead 512 Bytes     (-) - Go Back a 512 Bytes     (Q)uit to DOS"
LOCATE 15, 1: PRINT "(W)rite Block to File        (E)dit Mode                   (J)ump Section"
LOCATE 16, 1: PRINT "(G)et Read Data              (P)aste Captured Data         (C)lear Captured Data"
LOCATE 18, 1: PRINT "(B) - Change Byte            (H) - Change Byte in Hex      (Q)uit to BROWSE MODE"
LOCATE 19, 1: PRINT "(T) - Enter TEXT Mode        (RETURN KEY) - Exit TEXT Mode (ARROW KEYS) - Cursor"


5 SEEK #1, 1 + (ps * 512): o$ = INPUT$(512, 1): COLOR 3
FOR t = 1 TO LEN(o$): POKE (t * 2) - 2, ASC(MID$(o$, t, 1)): POKE (t * 2) - 1, 7: NEXT t
FOR I = t TO 512: POKE (I * 2) - 2, ASC("-"): POKE (I * 2) - 1, 1: NEXT I: bps = ps
LOCATE 9, 24: PRINT LTRIM$(STR$((ps * 512) + 1)); "  "
LOCATE 9, 33: PRINT "-"; LTRIM$(STR$(LOC(1))); "  "
LOCATE 10, 24: PRINT HEX$((ps * 512) + 1); "  "
LOCATE 10, 33: PRINT "-"; HEX$(LOC(1)); "  "
9 COLOR 1: LOCATE 12, 1: PRINT "Byte:              Position:            Total Position:                     "
  COLOR 12: LOCATE 10, 51: PRINT "BROWSE MODE "

10 t$ = UCASE$(INKEY$): IF t$ = "" THEN GOTO 10
IF t$ = "Q" THEN COLOR 7, 0: CLS : PRINT "Tronix Developer's 1996.": PRINT : END
IF t$ = "E" THEN LOCATE 10, 51: COLOR 12, 0: PRINT "EDIT MODE   ": GOSUB 500: GOTO 9
IF t$ = "G" THEN cap$ = o$ + SPACE$(512): cap = 1
IF t$ = "C" THEN cap = 0: cap$ = ""
IF t$ = "W" THEN
        bx = LEN(o$): o$ = ""
        FOR t = 1 TO bx: o$ = o$ + CHR$(PEEK((t * 2) - 2)): NEXT t
        SEEK #1, 1 + (ps * 512): PUT #1, , o$
END IF
IF cap = 1 AND t$ = "P" THEN
        FOR t = 1 TO LEN(o$): POKE (t * 2) - 2, ASC(MID$(cap$, t, 1)): POKE (t * 2) - 1, 7: NEXT t
        FOR I = t TO 512: POKE (I * 2) - 2, ASC("-"): POKE (I * 2) - 1, 1: NEXT I: bps = ps
        o$ = LEFT$(cap$, LEN(o$))
END IF
IF t$ = "J" THEN
        GETTEXT 12, 57, tra$, 8
        bx = VAL(tra$)
        IF bx > 0 AND bx <= LOF(1) THEN bx = INT((bx - 1) / 512): ps = bx
        LOCATE 12, 57: PRINT SPACE$(8)
END IF
IF (t$ = "+" OR t$ = "=") AND LOC(1) < LOF(1) THEN ps = ps + 1
IF (t$ = "-" OR t$ = "_") AND ps > 0 THEN ps = ps - 1
IF ps <> bps THEN GOTO 5 ELSE GOTO 10

500 DEF SEG = &HB800
    x = 1: y = 1
    LOCATE 12, 6, 0: PRINT USING "###"; PEEK(((((x - 1) * 80) + y) * 2) - 2)
    LOCATE 12, 11: PRINT "/  "; HEX$(PEEK(((((x - 1) * 80) + y) * 2) - 2)); "  "
    LOCATE 12, 30: PRINT USING "###"; (((x - 1) * 80) + y - 1)
    LOCATE 12, 34: PRINT "/ "; HEX$(((x - 1) * 80) + y - 1); " "
    LOCATE 12, 57: PRINT LTRIM$(STR$((ps * 512) + 1 + (((x - 1) * 80) + y - 1))); "   "
    LOCATE 12, 65: PRINT "/  "; HEX$((ps * 512) + 1 + (((x - 1) * 80) + y - 1)); "   "
   
    LOCATE 1, 1, 1
505 g$ = INKEY$: IF g$ = "" THEN GOTO 505
IF text = 0 THEN
    IF UCASE$(g$) = "Q" THEN GOTO 510
    IF UCASE$(g$) = "B" THEN
       GETTEXT 12, 6, tra$, 3
       POKE ((((x - 1) * 80) + y) * 2) - 2, VAL(tra$)
    END IF
    IF UCASE$(g$) = "H" THEN
       GETTEXT 12, 14, tra$, 2
       POKE ((((x - 1) * 80) + y) * 2) - 2, VAL("&H" + tra$)
    END IF
    IF UCASE$(g$) = "T" THEN text = 1: g$ = "": LOCATE 10, 51: COLOR 12, 0: PRINT "TEXT MODE"
END IF

IF text = 1 AND g$ <> "" THEN
        IF g$ = CHR$(13) THEN text = 0: LOCATE 10, 51: COLOR 12, 0: PRINT "EDIT MODE"
        IF ASC(g$) > 31 THEN COLOR 7, 0: PRINT g$: g$ = " M"
        IF g$ = CHR$(8) THEN g$ = " K"
END IF
    g2$ = UCASE$(RIGHT$(g$, 1))
    bx = x: by = y
507 IF g2$ = "H" THEN x = x - 1
    IF x < 1 THEN x = 1
    IF g2$ = "P" THEN x = x + 1
    IF g2$ = "K" THEN y = y - 1
    IF g2$ = "M" THEN y = y + 1
    IF y > 80 THEN y = 1: g2$ = "P": GOTO 507
    IF y < 1 AND x > 1 THEN y = 80: g2$ = "H": GOTO 507
    IF y < 1 AND x = 1 THEN y = 1
    IF PEEK(((((x - 1) * 80) + y) * 2) - 1) = 1 THEN y = by: x = bx
    LOCATE 12, 6, 0: PRINT USING "###"; PEEK(((((x - 1) * 80) + y) * 2) - 2)
    LOCATE 12, 11: PRINT "/  "; HEX$(PEEK(((((x - 1) * 80) + y) * 2) - 2)); "  "
    LOCATE 12, 30: PRINT USING "###"; (((x - 1) * 80) + y - 1)
    LOCATE 12, 34: PRINT "/ "; HEX$(((x - 1) * 80) + y - 1); " "
    LOCATE 12, 57: PRINT LTRIM$(STR$((ps * 512) + 1 + (((x - 1) * 80) + y - 1))); "   "
    LOCATE 12, 65: PRINT "/  "; HEX$((ps * 512) + 1 + (((x - 1) * 80) + y - 1)); "   "
    LOCATE x, y, 1, 6, 8
GOTO 505
510 LOCATE 1, 1, 0: RETURN

DEFINT A-Z
SUB GETTEXT (x, y, t$, stp)
t$ = ""
back: g$ = UCASE$(INKEY$): LOCATE x, LEN(t$) + y, 1: IF g$ = "" THEN GOTO back:
IF ((ASC(g$) >= 32 AND ASC(g$) <= 92) OR g$ = " ") AND LEN(t$) < stp THEN t$ = t$ + g$
IF LEN(t$) > 0 AND g$ = CHR$(8) THEN t$ = LEFT$(t$, LEN(t$) - 1)
IF g$ = CHR$(13) THEN GOTO gow:
LOCATE x, y: PRINT t$; STRING$(stp - LEN(t$), " ")
GOTO back:
gow: LOCATE , , 0
END SUB

