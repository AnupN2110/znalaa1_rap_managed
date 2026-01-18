@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Travel root entity'
@Metadata.ignorePropagatedAnnotations: true
define root view entity znalaa1_travel_r
  as select from /dmo/travel_m as travel
  composition [0..*] of znalaa1_booking_c        as _booking
  association [0..1] to /DMO/I_Agency            as _agency on $projection.AgencyId = _agency.AgencyID
  association [0..1] to /DMO/I_Customer          as _cust   on $projection.CustomerId = _cust.CustomerID
  association [0..1] to /DMO/I_Overall_Status_VH as _status on $projection.OverallStatus = _status.OverallStatus
  association [0..1] to I_Currency               as _curr   on $projection.CurrencyCode = _curr.Currency
{
  key travel_id       as TravelId,
      agency_id       as AgencyId,
      customer_id     as CustomerId,
      begin_date      as BeginDate,
      end_date        as EndDate,
      @Semantics.amount.currencyCode : 'CurrencyCode'
      booking_fee     as BookingFee,
      @Semantics.amount.currencyCode : 'CurrencyCode'
      total_price     as TotalPrice,
      currency_code   as CurrencyCode,
      description     as Description,
      overall_status  as OverallStatus,
      created_by      as CreatedBy,
      created_at      as CreatedAt,
      last_changed_by as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at as LastChangedAt,
      _agency,
      _cust,
      _status,
      _curr,
      _booking

}
