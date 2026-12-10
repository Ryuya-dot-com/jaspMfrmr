# G-study and D-study

## Which scores enter the comparison?

The G-study estimates how much observed composite scores vary across persons, raters, tasks and their interactions. Criteria and their weights are fixed. Each scoring occasion must have all required IDs and criterion scores. Check the complete and omitted counts in *Fixed criterion composite*. A valid zero contributes to the composite. A blank criterion score makes that occasion incomplete.

## How many raters should I enter?

- **Crossed** means the same raters score every task for a person. Enter the total number of distinct raters for that person.
- **Nested** means each task has its own rater pool. Enter the number of raters for each task.

In *D-study scoring plans*, one reading is one rater scoring one essay or recording on every required criterion. Compare both readings and criterion ratings per person when matching workload.

The D-study plot shows projected coefficients as tasks per person increase. Each line holds the number of raters fixed. A and B mark the two plans in the table. For a nested design the line labels give raters per task.

Select **Explore task and rater counts** to enter a start, end and step for each count. For example, tasks from 2 to 8 by 2 and raters from 1 to 3 by 1 produce 12 plans. Enter the same start and end to hold a count fixed. Each exact combination appears in *D-study projections*, including when the comparison plot is off. The end is included if reached by the step. Use positive integers and up to 10,000 combinations per analysis. A and B are marked on the plot when they belong to the selected combinations.

These are projections from the observed G-study variance components, assuming the future tasks and raters are sampled under the same design.

## Which coefficient answers the decision?

**G (relative)** concerns the stability of relative standing when tasks and raters are sampled again. **Phi (absolute)** concerns the reproducibility of score levels. Its error also includes shifts such as differences in task difficulty or rater severity that affect everyone. Phi describes a plan as a whole. It cannot give an individual candidate's probability of passing. Relative and absolute SEM express the corresponding measurement error in composite-score units.

A second rating of the same recording and a rating of a second speaking task can cost the same. Fewer distinct tasks give the person fewer opportunities to demonstrate different performances. Alongside the coefficients, consider which required content each plan samples and whether it preserves the intended criterion weights.

## References

For the distinction between relative and absolute decisions and the role of task and rater sampling, see Brennan (2001). [Generalizability Theory](https://doi.org/10.1007/978-1-4757-3456-0)

The JASP results include software citations for the application, module and estimation engine, with the versions used for this analysis.
