# Business Findings & Revenue Recovery Analysis

**Author:** Kaleb Dyess
**Date:** December 2026

## Executive Summary

The LTL Freight Management and Revenue Recovery
System analyzed a synthetic transportation dataset
containing 10,000 shipments and 3,000 inspections.

The system generated 2,212 potential billing
adjustments totaling $337,944.30 in net simulated
revenue adjustments.

## Revenue Recovery Breakdown

| Adjustment Type | Count | Net Adjustment | Average | Net Share |
|---|---:|---:|---:|---:|
| Reweigh | 865 | $192,400.54 | $222.43 | 56.93% |
| Weight and Class | 338 | $77,288.73 | $228.66 | 22.87% |
| Linear Footage | 375 | $64,409.28 | $171.76 | 19.06% |
| Extreme Length | 160 | $20,000.00 | $125.00 | 5.92% |
| Reclassification | 474 | -$16,154.25 | -$34.08 | -4.78% |
| Total | 2,212 | $337,944.30 | | 100% |

## Key Finding 1: Weight Accuracy

Reweigh adjustments generated the largest net
financial impact and represented the most frequent
adjustment category.

With 865 adjustments totaling $192,400.54,
reweighs accounted for 56.93% of net potential
revenue.

Recommendation:
Prioritize weight verification and monitor recurring
weight discrepancies across customers and terminals.

## Key Finding 2: Combined Weight and Class

Combined weight and classification adjustments
generated $77,288.73 across 338 records.

This category produced the highest average
adjustment value at $228.66.

Recommendation:
Support comprehensive freight inspections that
evaluate both shipment weight and classification.

## Key Finding 3: Linear Footage

Linear footage adjustments generated $64,409.28
across 375 records.

The system evaluates both physical and weight-based
linear footage to determine billable footage.

Recommendation:
Standardize shipment measurement procedures and
validate total shipment weight when evaluating
linear footage eligibility.

## Key Finding 4: Extreme Length

Extreme length adjustments generated $20,000
across 160 records using a simulated flat charge
of $125 per adjustment.

Recommendation:
Consistently identify freight measuring 84 inches
or greater and evaluate applicable carrier pricing.

## Key Finding 5: Billing Accuracy

Reclassification produced a net reduction of
$16,154.25 across 474 adjustments.

This demonstrates that freight auditing supports
billing accuracy in both directions rather than
exclusively increasing carrier revenue.

Recommendation:
Maintain accurate classification procedures and
review both positive and negative billing adjustments.

## Operational Recommendations

- Monitor freight discrepancies by customer.
- Track inspection performance by terminal.
- Prioritize high-impact auditing opportunities.
- Standardize freight measurement procedures.
- Maintain accurate pricing reference data.
- Require approval before applying adjustments.
- Prevent duplicate billing adjustments.
- Monitor positive and negative financial impacts.
- Develop executive reporting dashboards.

## Business Value

The system demonstrates how transportation
organizations can use relational databases,
automated business rules, and operational analytics
to support:

- Freight billing accuracy
- Revenue protection
- Financial reconciliation
- Operational visibility
- Internal controls
- Data-driven decision-making

## Limitations

All records and pricing are synthetic.

The financial results represent potential net
billing adjustments, not actual recovered revenue.

All 2,212 adjustments remain pending review.

The distribution of discrepancies reflects the
synthetic data generation process and should not
be interpreted as an actual carrier's performance.

Operational recommendations are illustrative and
would require validation against real business data.

## Next Phase

The database will serve as the foundation for
Project 02: Revenue Recovery & Carrier Performance
Dashboard, using Power BI, SQL, Power Query, and DAX
to transform operational data into interactive
business intelligence reporting.