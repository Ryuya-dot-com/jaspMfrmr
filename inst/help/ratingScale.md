# Many-Facet Rating Scale Model

## Which ratings entered the analysis?

Compare **Rating cells** and **Used** in *Scoring sheet*. A zero within the rubric range is a valid rating. A blank is a missing rating and is omitted. Trace omissions to their input rows in *Omitted ratings and repeated entries*. An allowed category can have zero observations. If a rubric endpoint was never observed, enter the endpoints under *Specify possible rating range*.

## Did the raters score the same work?

One person can submit several essays or recordings. Assign a performance ID that both raters use for the same work within that person. Compare *Shared persons* with *Shared performances* in *Rater overlap*. Identify the work in *Performances scored by multiple raters*. Missing performance IDs on either side leave shared performances unknown. Zero shared performances means no direct overlap on work. Links through other persons or facets may still support a model comparison.

## Which panel is more severe?

*Rater severity contrast (A minus B)* subtracts B's mean severity from A's, weighting raters equally within each panel. **A positive estimate points to greater severity in A**, hence a lower expected rating under otherwise identical conditions. Read the shared-performance count, 95% interval and inference status together. Few shared performances give limited direct evidence. An interval containing zero leaves the direction uncertain. If inference is withheld, read the reason before drawing a conclusion.

## Why are there three scores for one person?

- **Observed mean** averages the usable ratings the person actually received.
- **Fair(M)** is the model-expected rating at that person's measure with the facets at their mean locations.
- **Common-plan mean** is the expected rating under the same weighted combinations of raters, tasks and criteria for everyone. The *Common rating plan* table lists those combinations and weights.

All three use the original rating scale. The conditional 95% bounds transform uncertainty about the person's ability into an interval for the **common-plan expected rating**, keeping calibration and plan weights fixed. They exclude calibration uncertainty and the variation of individual future ratings.

## What should I revisit in the residual plot?

First-component loadings can suggest criteria whose ratings move together after accounting for the model. Their signs can be reversed together. Revisit the original ratings for those criteria. If a group has no plot, read its status in *Residual PCA: first contrast* for limitations of overlap or of the correlation matrix.
