@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Booking child entity'
@Metadata.ignorePropagatedAnnotations: true
define view entity znalaa1_booking_c
  as select from /dmo/booking_m as booking
  association        to parent znalaa1_travel_r as _travel  on $projection.TravelId = _travel.TravelId
  association [0..1] to /DMO/I_Customer         as _cust    on $projection.CustomerId = _cust.CustomerID
  association [0..1] to /DMO/I_Carrier          as _carrier on $projection.CarrierId = _carrier.AirlineID
  association [1..*] to /DMO/I_Connection       as _conn    on $projection.ConnectionId = _conn.ConnectionID
{
  key travel_id       as TravelId,
  key booking_id      as BookingId,
      booking_date    as BookingDate,
      customer_id     as CustomerId,
      carrier_id      as CarrierId,
      connection_id   as ConnectionId,
      flight_date     as FlightDate,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      flight_price    as FlightPrice,
      currency_code   as CurrencyCode,
      booking_status  as BookingStatus,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at as LastChangedAt,
      _cust,
      _carrier,
      _conn,
      _travel
}
