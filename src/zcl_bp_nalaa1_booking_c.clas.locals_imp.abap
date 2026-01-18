CLASS lhc_znalaa1_booking_c DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS caltotprice FOR DETERMINE ON MODIFY
      IMPORTING keys FOR znalaa1_booking_c~caltotprice.

ENDCLASS.

CLASS lhc_znalaa1_booking_c IMPLEMENTATION.

  METHOD caltotprice.
    MODIFY ENTITIES OF znalaa1_travel_r IN LOCAL MODE
    ENTITY znalaa1_travel_r
    EXECUTE calculate_price
    FROM CORRESPONDING #( keys ).
  ENDMETHOD.

ENDCLASS.

*"* use this source file for the definition and implementation of
*"* local helper classes, interface definitions and type
*"* declarations
