# G-study and D-study

Compare readings per person, G, Phi and the standard errors of measurement for plans A and B in **D-study scoring plans**. Check the weights and the number of complete scoring occasions in **Fixed criterion composite**.

Expand **G-study: observed assignment and variance components** for the data behind the projections. Select **Plots → G-study variance components** to add the plot to that section. A note under the plans identifies when negative variance estimates were set to zero for projection.

## Which scores enter the comparison?

The G-study estimates how much observed composite scores vary across persons, raters, tasks and their interactions. Criteria and their weights are fixed. Each scoring occasion must have all required IDs and criterion scores. Check the complete and omitted counts in *Fixed criterion composite*. A valid zero contributes to the composite. A blank criterion score makes that occasion incomplete. In long format, rows without a person, rater or task ID are counted separately because their scoring occasions cannot be identified. A criterion seen only on those rows still belongs to the composite.

The variance plot groups universe-score variance with components of relative error. Facet effects without persons, including the rater-by-task interaction in a crossed design, contribute additional error for absolute decisions.

In long format, assign **Essay or recording ID** when the same person gives two responses to the same task and the same rater scores both. Use one ID across the criterion rows for the first response and another for the second. The writing example uses `EssayID`.

## Check weights and score units

Select **Specify fixed criterion weights**. Paste two tab-separated columns including the headers. Use the criterion names on the sheet. On a Mac, press Command + Enter to apply the change.

~~~text
Criterion	Weight
Content	0.50
Organization	0.30
Language	0.20
~~~

Check the weight sum in *Fixed criterion composite*. Entering 50, 30 and 20 instead multiplies the composite score and its SEM by 100 while G and Phi stay the same. The rating model's common rating plan separately normalizes its weights to sum to one.

With 180 scoring occasions and three criteria, one blank leaves 539 usable ratings and 179 complete occasions. Check the original before assigning any value to that blank.

## How many raters should I enter?

Check the roster for repeated rater numbers. With one rater per task on two tasks, a person sees one distinct rater if the same rater handles both tasks, or two if each task has its own pool.

- **Crossed** means the same raters score every task for a person. Enter the total number of distinct raters for that person.
- **Nested** means each task has its own rater pool. Enter the number of raters for each task.

In *D-study scoring plans*, one reading is one rater scoring one essay or recording on every required criterion. Compare both readings and criterion ratings per person when matching workload.

The D-study plot shows projected coefficients as tasks per person increase. Each line holds the number of raters fixed. A and B mark the two plans in the table. When both plans are shown and require the same number of readings per person with different task counts, the subtitle gives each allocation as tasks × raters per task. For a nested design the line labels give raters per task. When the task count is fixed and several rater counts are requested, the horizontal axis shows raters and the subtitle gives the fixed task count. Each point represents one requested plan. If a coefficient or variance percentage is undefined, the results give the reason.

Select **Explore task and rater counts** to enter a start, end and step for each count. For example, tasks from 2 to 8 by 2 and raters from 1 to 3 by 1 produce 12 plans. Enter the same start and end to hold a count fixed. Each exact combination appears in *D-study projections*, including when the comparison plot is off. The end is included if reached by the step. Use positive integers and up to 10,000 combinations per analysis. A and B are marked on the plot when they belong to the selected combinations.

These are projections from the observed G-study variance components, assuming the future tasks and raters are sampled under the same design.

## Which coefficient answers the decision?

**G (relative)** concerns the stability of relative standing when tasks and raters are sampled again. **Phi (absolute)** concerns the reproducibility of score levels. Its error also includes shifts such as differences in task difficulty or rater severity that affect everyone. Phi describes a plan as a whole. It cannot give an individual candidate's probability of passing. Relative and absolute SEM express the corresponding measurement error in composite-score units.

A second rating of the same recording and a rating of a second speaking task can cost the same. Fewer distinct tasks give the person fewer opportunities to show what they can do across tasks. Alongside the coefficients, consider which required content each plan samples and whether it preserves the intended criterion weights.

## Check overlap and set a reference

**Rater overlap heatmap** shows shared work or persons. When raters are nested within tasks, the same rater ID on two tasks represents two different raters. Under **D-study plan comparison**, select **Show a reference line** to mark a coefficient between 0 and 1 on both panels. Choose a value appropriate to your decision. The line does not change any estimate.

## Compare the scoring plans in R

Select **Show R script** and copy the code at the end of the results into R with the mfrmr revision in this module’s lockfile installed. Choose a UTF-8 CSV with the same rows and column names as the JASP analysis, or replace the opening CSV assignment with `sheet <- your_data`. The code carries over the criterion weights, crossed or nested assignment, and the rater and task counts for plans A and B.

Read `g$variance_components` alongside the variance plot to see which sources contribute most variation. In `d`, G addresses relative standing and Phi addresses absolute scores. In the JASP projection plot, follow a line at a fixed number of raters to see how more tasks affect precision. Markers A and B correspond to the plan table.

## References

For the distinction between relative and absolute decisions and the role of task and rater sampling, see Brennan (2001). [Generalizability Theory](https://doi.org/10.1007/978-1-4757-3456-0)

The JASP results include software citations for the application, module and estimation engine, with the versions used for this analysis.

## Reading the saved examples

Opening a starter example calculates the variance components and scoring plan figures in the current JASP language.

**Allocating two readings.** What changes if two readings go to one task or to two tasks? Both plans give G = 0.788 for ranking people. For absolute scores, Φ is 0.597 for two raters on one task and 0.552 for one rater on two tasks. The second plan samples a second task.
