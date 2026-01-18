CLASS lhc_znalaa1_travel_r DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR znalaa1_travel_r RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR znalaa1_travel_r RESULT result.
    METHODS validate_agencyid FOR VALIDATE ON SAVE
      IMPORTING keys FOR znalaa1_travel_r~validate_agencyid.

    METHODS calculate_price FOR MODIFY
      IMPORTING keys FOR ACTION znalaa1_travel_r~calculate_price.

    METHODS caltotprice FOR DETERMINE ON MODIFY
      IMPORTING keys FOR znalaa1_travel_r~caltotprice.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE znalaa1_travel_r.

    METHODS earlynumbering_cba_booking FOR NUMBERING
      IMPORTING entities FOR CREATE znalaa1_travel_r\_booking.



ENDCLASS.

CLASS lhc_znalaa1_travel_r IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.

    DATA lt_travel TYPE TABLE FOR MAPPED EARLY znalaa1_travel_r.
    DATA ls_travel LIKE LINE OF lt_travel.

    DATA(lt_entities) = entities.
    DELETE lt_entities WHERE TravelId IS NOT INITIAL.

    TRY.
        cl_numberrange_runtime=>number_get(
          EXPORTING
             nr_range_nr       = '01'
             object            = '/DMO/TRV_M'
             quantity          = CONV #( lines( lt_entities ) )
            IMPORTING
              number            = DATA(l_latest_number)
              returncode        = DATA(l_subrc)
              returned_quantity = DATA(l_qty)
        ).
      CATCH cx_nr_object_not_found.
      CATCH cx_number_ranges INTO DATA(lo_error).
        LOOP AT lt_entities INTO DATA(ls_entities).
          APPEND VALUE #( %cid = ls_entities-%cid
                          %key = ls_entities-%key ) TO failed-znalaa1_travel_r.
          APPEND VALUE #( %cid = ls_entities-%cid
                          %key = ls_entities-%key
                          %msg = lo_error ) TO reported-znalaa1_travel_r.
        ENDLOOP.
        EXIT.
    ENDTRY.

    ASSERT l_qty = lines( lt_entities ).
    DATA(l_new_num) = l_latest_number - l_qty.
    LOOP AT lt_entities INTO ls_entities.
      l_new_num = l_new_num + 1.
      ls_travel = VALUE #( %cid = ls_entities-%cid
                           TravelId = l_new_num ).

      APPEND ls_travel TO mapped-znalaa1_travel_r.
    ENDLOOP.

  ENDMETHOD.



  METHOD earlynumbering_cba_Booking.

    DATA lt_booking TYPE TABLE FOR MAPPED EARLY znalaa1_booking_c.
    DATA ls_booking LIKE LINE OF lt_booking.

    READ ENTITIES OF znalaa1_travel_r IN LOCAL MODE
       ENTITY znalaa1_travel_r BY \_booking
      FROM CORRESPONDING #( entities )
      LINK DATA(lt_link).

    SORT lt_link BY target DESCENDING.
    READ TABLE lt_link INTO DATA(ls_link) INDEX 1.
    IF sy-subrc EQ 0.
      DATA(l_new_bookingid) = ls_link-target-BookingId + 1.
    ELSE.
      l_new_bookingid =  1.
    ENDIF.

    LOOP AT entities INTO DATA(ls_entities).
      LOOP AT ls_entities-%target INTO DATA(ls_target) WHERE TravelId = ls_entities-TravelId.
        ls_booking = VALUE #( %cid = ls_target-%cid
                              TravelId = ls_target-TravelId
                              bookingid = l_new_bookingid ).
        APPEND ls_booking TO mapped-znalaa1_booking_c.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD validate_agencyid.

    DATA l_agencyid TYPE /dmo/i_agency-AgencyID.

    READ ENTITY IN LOCAL MODE znalaa1_travel_r
    FIELDS ( AgencyId ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travel).

    READ TABLE lt_travel INTO DATA(ls_travel) INDEX 1.

    SELECT SINGLE FROM /DMO/I_Agency
    FIELDS AgencyID
    WHERE AgencyID = @ls_travel-AgencyId
    INTO @l_agencyid.

    IF sy-subrc NE 0.
      APPEND VALUE #( %tky = ls_travel-%tky ) TO failed-znalaa1_travel_r.
      APPEND VALUE #( %tky = ls_travel-%tky
                      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                     text = 'Invalid AgencyID' )
                       ) TO reported-znalaa1_travel_r.
    ENDIF.





  ENDMETHOD.

  METHOD calculate_price.
    DATA l_booking_price TYPE /dmo/flight_price.

    READ ENTITIES OF znalaa1_travel_r IN LOCAL MODE
    ENTITY znalaa1_travel_r
    FIELDS ( BookingFee CurrencyCode )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travel).


    READ ENTITIES OF znalaa1_travel_r IN LOCAL MODE
    ENTITY znalaa1_travel_r BY \_booking
    FIELDS ( FlightPrice CurrencyCode )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_booking).

    LOOP AT lt_travel INTO DATA(ls_travel).
      LOOP AT lt_booking INTO DATA(ls_booking).
        l_booking_price = l_booking_price + ls_booking-FlightPrice.
      ENDLOOP.
      ls_travel-TotalPrice = ls_travel-BookingFee + l_booking_price.
      MODIFY lt_travel FROM ls_travel TRANSPORTING TotalPrice.
    ENDLOOP.

    MODIFY ENTITIES OF znalaa1_travel_r IN LOCAL MODE
    ENTITY znalaa1_travel_r
    UPDATE FIELDS ( TotalPrice )
    WITH CORRESPONDING #( lt_travel ).

  ENDMETHOD.

  METHOD caltotprice.
    MODIFY ENTITIES OF znalaa1_travel_r IN LOCAL MODE
    ENTITY znalaa1_travel_r
    EXECUTE calculate_price
    FROM CORRESPONDING #( keys ).
  ENDMETHOD.

ENDCLASS.
