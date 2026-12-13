import QtQuick
import JASP
import JASP.Controls

Form
{
    info: qsTr("Fit shared thresholds (RSM), criterion-specific thresholds (PCM), or criterion-specific thresholds and discrimination (GMFRM).")

    DropDown
    {
        id: ratingFormat
        name: "layout"
        label: qsTr("Rating format")
        values: [
            { label: qsTr("One rating column"), value: "long" },
            { label: qsTr("One column per criterion"), value: "wide" }
        ]
    }

    CheckBox { id: inspectMode; name: "inspectOnly"; label: qsTr("Inspect assignments without fitting the model") }

    VariablesForm
    {
        AvailableVariablesList { name: "allVariables" }

        AssignedVariablesList
        {
            name: "person"
            title: qsTr("Person ID")
            info: qsTr("Identifies the person who wrote the essay or made the recording.")
            singleVariable: true
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "rater"
            title: qsTr("Rater ID (optional)")
            info: qsTr("Select the rater here to inspect overlap. The rater is included as a model facet.")
            singleVariable: true
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "responseId"
            enabled: !unitIsPerformance.checked
            title: qsTr("Essay or recording ID (optional)")
            info: qsTr("Use the same ID when two raters score the same essay or recording. Give a second essay or recording by that person a different ID.")
            singleVariable: true
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "facets"
            title: qsTr("Other facets")
            info: qsTr("Select additional facets such as task. For long data include the criterion here. Higher facet measures correspond to lower expected ratings.")
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "score"
            visible: ratingFormat.currentValue === "long"
            title: qsTr("Rating")
            info: qsTr("Integer rating for each observation. Ordinal category labels must give their numeric scores.")
            singleVariable: true
            allowedColumns: ["scale", "ordinal"]
        }
        AssignedVariablesList
        {
            name: "criteria"
            title: qsTr("Criterion score columns")
            info: qsTr("Select the integer rating columns. Each column name identifies a criterion. A blank cell is a missing rating.")
            visible: ratingFormat.currentValue === "wide"
            allowedColumns: ["scale", "ordinal"]
        }
    }

    CheckBox
    {
        id: unitIsPerformance
        name: "personIsPerformance"
        label: qsTr("Use the person ID as the essay or recording ID")
        info: qsTr("Select this when the person ID identifies a globally unique essay or recording.")
    }
    CheckBox
    {
        name: "overlapMap"
        label: qsTr("Rater overlap heatmap")
        DropDown
        {
            name: "overlapUnit"
            values: [
                { label: qsTr("Shared essays or recordings"), value: "performances" },
                { label: qsTr("Shared persons"), value: "persons" }
            ]
        }
    }
    CheckBox
    {
        name: "showAssignment"
        label: qsTr("Show rating rows and rater overlap")
        visible: !inspectMode.checked
        info: qsTr("Open the rating rows and rater overlap below the summary. Rows requiring review appear first.")
    }
    CheckBox
    {
        id: fixedLocations
        name: "useAnchors"
        enabled: !inspectMode.checked
        label: qsTr("Fix known facet locations or abilities (anchors)")
        info: qsTr("Supply reference logits for facet levels. With ordinary JML, use the Person ID column name and the person or script ID to fix its ability.")
        TextArea
        {
            name: "anchorCells"
            visible: fixedLocations.checked
            height: 145 * preferencesModel.uiScale
            title: qsTr("Paste three columns with headers Facet, Level and Anchor")
            useTabAsSpaces: false
        }
    }

    CheckBox
    {
        id: ratingRange
        name: "specifyRange"
        label: qsTr("Specify possible rating range")
        info: qsTr("By default, the endpoints are the lowest and highest observed ratings. Enter the scoring rubric endpoints if either is absent.")
        IntegerField { visible: ratingRange.checked; name: "ratingMin"; label: qsTr("Minimum"); defaultValue: 0; negativeValues: true }
        IntegerField { visible: ratingRange.checked; name: "ratingMax"; label: qsTr("Maximum"); defaultValue: 4; negativeValues: true }
    }

    DropDown
    {
        id: modelChoice
        name: "measurementModel"
        label: qsTr("Measurement model")
        values: [
            { label: qsTr("Common thresholds (RSM)"), value: "RSM" },
            { label: qsTr("Thresholds by criterion (PCM)"), value: "PCM" },
            { label: qsTr("Thresholds and discrimination by criterion (GMFRM)"), value: "GMFRM" }
        ]
    }
    DropDown
    {
        name: "modelCriterion"
        visible: modelChoice.currentValue !== "RSM" && ratingFormat.currentValue === "long"
        label: qsTr("Criterion for model parameters")
        source: "facets"
        addEmptyValue: true
    }
    DropDown
    {
        name: "shownCriterion"
        visible: modelChoice.currentValue !== "RSM" && ratingFormat.currentValue === "long"
        label: qsTr("Criterion for thresholds and curves (blank for all)")
        source: [{ name: "modelCriterion", use: "levels" }]
        addEmptyValue: true
    }
    DropDown
    {
        name: "shownWideCriterion"
        visible: modelChoice.currentValue !== "RSM" && ratingFormat.currentValue === "wide"
        label: qsTr("Criterion for thresholds and curves (blank for all)")
        source: "criteria"
        addEmptyValue: true
    }
    DropDown
    {
        id: calibrationMethod
        name: "estimationMethod"
        label: qsTr("Calibration method")
        info: qsTr("Choose JML for a FACETS Table 7 comparison with matching settings. MML reports EAP person measures.")
        values: modelChoice.currentValue === "GMFRM" ? [
            { label: qsTr("Marginal maximum likelihood (MML)"), value: "MML" }
        ] : [
            { label: qsTr("Marginal maximum likelihood (MML)"), value: "MML" },
            { label: qsTr("Joint maximum likelihood (JML)"), value: "JML" }
        ]
    }

    Section
    {
        title: qsTr("Adjusted scores")
        columns: 1
        CheckBox
        {
            name: "fairAverage"
            label: qsTr("Person fair averages")
            info: qsTr("Show the observed mean and Fair(M) on the original rating scale.")
            CheckBox
            {
                name: "commonPlan"
                label: qsTr("Score everyone on a common rating plan")
                DropDown
                {
                    id: planChoice
                    name: "planMode"
                    values: [
                        { label: qsTr("Equal weight to each distinct observed facet combination"), value: "observed" },
                        { label: qsTr("Specify combinations and weights"), value: "custom" }
                    ]
                }
                TextArea
                {
                    name: "planCells"
                    height: 145 * preferencesModel.uiScale
                    title: qsTr("Paste plan from a spreadsheet")
                    visible: planChoice.currentValue === "custom"
                    info: qsTr("Include a header for each model facet and optionally Weight. Paste tab-separated cells, with one row per combination.")
                    useTabAsSpaces: false
                }
            }
            CheckBox
            {
                name: "scoreComparison"
                label: qsTr("Compare scores for one person")
                info: qsTr("Show the observed mean and Fair(M). Select a common rating plan above to include its expected rating.")
                DropDown
                {
                    name: "scorePerson"
                    label: qsTr("Person (blank for first in table)")
                    source: [{ name: "person", use: "levels" }]
                    addEmptyValue: true
                }
            }
        }

    }
    Section
    {
        title: qsTr("Rating diagnostics")
        columns: 1
        DropDown
        {
            name: "fitStatistic"
            visible: calibrationMethod.currentValue === "MML"
            label: qsTr("Fit statistics in measure tables")
            info: qsTr("Expand Facet measures, separation and thresholds for facet fit, or Person score details for person fit.")
            values: [
                { label: qsTr("Posterior-integrated mean squares"), value: "posterior" },
                { label: qsTr("Plug-in mean squares (Table 7 style)"), value: "plugin" }
            ]
        }
        CheckBox { name: "unexpectedRatings"; label: qsTr("Unexpected ratings") }
        CheckBox
        {
            name: "matchedWork"
            label: qsTr("Compare ratings of the same work")
            info: qsTr("Compare original scores within the same person, work and other facet levels. Leave filters blank for all matches. Available before fitting the model.")
            DropDown
            {
                name: "workPerson"
                label: qsTr("Person")
                source: [{ name: "person", use: "levels" }]
                addEmptyValue: true
            }
            DropDown
            {
                name: "workResponse"
                label: qsTr("Essay or recording")
                visible: !unitIsPerformance.checked
                source: [{ name: "responseId", use: "levels" }]
                addEmptyValue: true
            }
            DropDown
            {
                name: "workWideCriterion"
                label: qsTr("Criterion")
                visible: ratingFormat.currentValue === "wide"
                source: "criteria"
                addEmptyValue: true
            }
            DropDown
            {
                id: workFacetChoice
                name: "workFacet"
                label: qsTr("Filter by a column in Other facets")
                visible: ratingFormat.currentValue === "long"
                source: "facets"
                addEmptyValue: true
            }
            DropDown
            {
                name: "workLevel"
                label: qsTr("Value to include")
                visible: ratingFormat.currentValue === "long" && workFacetChoice.currentValue !== ""
                source: [{ name: "workFacet", use: "levels" }]
                addEmptyValue: true
            }
            CheckBox { name: "workDifferences"; label: qsTr("Only show disagreements") }
            IntegerField { name: "workPage"; label: qsTr("Matched ratings page"); min: 1; defaultValue: 1 }
        }
        CheckBox { name: "raterAgreement"; label: qsTr("Exact agreement between raters") }
        CheckBox
        {
            name: "ratingCounts"
            label: qsTr("Rating counts by person and rater")
            info: qsTr("Show how many times each person received each rating and, when a rater ID is assigned, how often each rater used it. Also available when inspecting assignments.")
        }
        CheckBox
        {
            name: "raterCategoryPlot"
            label: qsTr("Category use by rater")
            info: qsTr("Compare how often each rater used each category. Available before fitting a model.")
            DropDown
            {
                name: "raterCategoryUnit"
                values: [
                    { label: qsTr("Percentage within each rater"), value: "percent" },
                    { label: qsTr("Number of ratings"), value: "count" }
                ]
            }
        }
        CheckBox { name: "categoryUse"; label: qsTr("Use of rating categories") }
        CheckBox
        {
            name: "raterCriterionBias"
            label: qsTr("Rater-by-criterion bias (FACETS Table 13)")
            info: qsTr("Does this rater score this criterion more severely or more leniently than their overall severity and the other model effects predict? Each row shows one rater and one criterion.")
            DropDown
            {
                name: "biasCriterion"
                visible: ratingFormat.currentValue === "long"
                label: qsTr("Criterion from Other facets")
                source: "facets"
                addEmptyValue: true
            }
            CheckBox { name: "biasHeatmap"; label: qsTr("Heatmap of extra severity") }
            CheckBox
            {
                name: "biasContrasts"
                label: qsTr("Compare extra severity (FACETS Table 14)")
                DropDown
                {
                    name: "biasDirection"
                    values: [
                        { label: qsTr("Raters within each criterion"), value: "raters" },
                        { label: qsTr("Criteria within each rater"), value: "criteria" }
                    ]
                }
            }
            CheckBox
            {
                name: "biasRatings"
                label: qsTr("Inspect ratings for one combination")
                DropDown
                {
                    name: "biasRaterLevel"
                    label: qsTr("Rater")
                    source: [{ name: "rater", use: "levels" }]
                    addEmptyValue: true
                }
                DropDown
                {
                    name: "biasCriterionLevel"
                    label: qsTr("Criterion")
                    visible: ratingFormat.currentValue === "long"
                    source: [{ name: "biasCriterion", use: "levels" }]
                    addEmptyValue: true
                }
                DropDown
                {
                    name: "biasWideLevel"
                    label: qsTr("Criterion")
                    visible: ratingFormat.currentValue === "wide"
                    source: "criteria"
                    addEmptyValue: true
                }
            }
        }
    }
    CheckBox
    {
        name: "saveScores"
        label: qsTr("Save person scores to the data")
        ComputedColumnField { name: "eapColumn"; visible: calibrationMethod.currentValue === "MML"; label: qsTr("Person EAP column"); placeholderText: "EAP" }
        ComputedColumnField { name: "jmlColumn"; visible: calibrationMethod.currentValue === "JML"; label: qsTr("Person JML measure column"); placeholderText: "PersonJML" }
        ComputedColumnField { name: "fairColumn"; label: qsTr("Fair(M) column"); placeholderText: "FairM" }
    }
    CheckBox
    {
        name: "showRScript"
        label: qsTr("Show R script")
        enabled: !inspectMode.checked
        info: qsTr("Reproduce the calibration and inspect person measures, facet measures and thresholds in R.")
    }
    Section
    {
        title: qsTr("Plots")
        columns: 1
        CheckBox
        {
            name: "precisionCurve"
            enabled: !inspectMode.checked
            label: qsTr("Measurement precision by ability")
            info: qsTr("Estimate precision for one person. The default plan counts each observed combination once.")
            DropDown
            {
                name: "precisionMetric"
                values: [
                    { label: qsTr("Conditional standard error"), value: "se" },
                    { label: qsTr("Test information"), value: "information" }
                ]
            }
            DoubleField { name: "precisionTheta"; label: qsTr("Reference ability (logits)"); min: -10; max: 10; negativeValues: true; defaultValue: 0 }
            CheckBox
            {
                name: "precisionCustom"
                label: qsTr("Specify one or two rating plans")
                info: qsTr("Paste tab-separated columns for all facets and Count. Use a positive whole number for the number of ratings per person in each row.")
                TextArea { name: "precisionPlanA"; title: qsTr("Plan A"); useTabAsSpaces: false }
                TextArea { name: "precisionPlanB"; title: qsTr("Plan B (optional)"); useTabAsSpaces: false }
            }
        }
        CheckBox
        {
            id: pathwayCheck
            name: "pathwayMap"
            label: qsTr("Pathway map")
            info: qsTr("Compare rater severity with fit. Higher points indicate stricter raters.")
            DropDown
            {
                name: "pathwayStatistic"
                label: qsTr("Horizontal axis")
                values: [
                    { label: qsTr("Infit"), value: "infit" },
                    { label: qsTr("Outfit"), value: "outfit" }
                ]
            }
        }
        CheckBox
        {
            id: residualCheck
            name: "residualMap"
            label: qsTr("Residual heatmap by person")
            info: qsTr("Inspect the largest absolute Pearson residual in each cell. The sign shows whether the rating was higher or lower than expected.")
            CheckBox { name: "residualFlagged"; label: qsTr("Only persons with an absolute residual of at least 2") }
            CheckBox { name: "residualDetails"; label: qsTr("Show the corresponding input rows"); checked: true }
            IntegerField { name: "residualPage"; label: qsTr("Residual map page"); min: 1; defaultValue: 1 }
        }
        CheckBox
        {
            name: "mapsByCriterion"
            visible: pathwayCheck.checked || residualCheck.checked
            label: qsTr("Use criteria for the pathway and residual maps")
            DropDown
            {
                name: "mapCriterion"
                visible: ratingFormat.currentValue === "long"
                label: qsTr("Criterion from Other facets")
                source: "facets"
                addEmptyValue: true
            }
        }
        CheckBox
        {
            name: "raterFitPlot"
            label: qsTr("Rater fit: infit and outfit")
            info: qsTr("Compare each rater's infit and outfit mean squares. The lines mark the expected value of 1.")
        }
        CheckBox
        {
            name: "raterForest"
            label: qsTr("Rater severity (forest plot)")
            checked: true
            info: qsTr("Assign a Rater ID to show every rater on one logit scale, with an individual 95% interval.")
        }
        CheckBox { name: "wrightMap"; label: qsTr("Wright map"); info: qsTr("Show persons and facet levels on the common logit scale.") }
        CheckBox { name: "categoryCurves"; label: qsTr("Category probability curves"); info: qsTr("Show the model probability of each rating category across the latent scale.") }
        CheckBox
        {
            name: "residualPca"
            label: qsTr("Residual PCA (first contrast)")
            info: qsTr("Plot first-component loadings from correlations of person-averaged standardized residuals. A shared-person or variation problem can withhold an individual plot.")
            DropDown
            {
                name: "pcaGrouping"
                values: [
                    { label: qsTr("Each facet separately"), value: "facet" },
                    { label: qsTr("Joint rating contexts"), value: "overall" },
                    { label: qsTr("Both groupings"), value: "both" }
                ]
            }
        }
    }
    Section
    {
        title: qsTr("Advanced panel comparison")
        columns: 1
        CheckBox
        {
            name: "compareRaters"
            label: qsTr("Compare rater or panel severity (A minus B)")
            info: qsTr("Assign a Rater ID above. Select raters for each side. Each rater has equal weight within their panel.")
            VariablesForm
            {
                AvailableVariablesList { name: "availableRaters"; title: qsTr("Raters"); source: [{ name: "rater", use: "levels" }] }
                AssignedVariablesList { name: "panelA"; title: qsTr("Panel A") }
                AssignedVariablesList { name: "panelB"; title: qsTr("Panel B") }
            }
            CheckBox { name: "benchmarkSensitivity"; enabled: fixedLocations.checked && !inspectMode.checked; label: qsTr("Release each fixed ability in turn") }
            CheckBox { name: "showPanelLinks"; label: qsTr("List essays or recordings scored by both panels") }
        }
    }

}
