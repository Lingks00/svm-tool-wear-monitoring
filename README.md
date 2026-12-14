<div align="center">

# Tool Condition Monitoring using Statistic Features-based Support Vector Machine Technique

**Can a machine tell when a cutting tool is wearing out, just from the forces and power it already measures?**

<img src="https://img.shields.io/badge/MATLAB-0076A8?style=flat" /> <img src="https://img.shields.io/badge/Machine%20Learning-7C3AED?style=flat" /> <img src="https://img.shields.io/badge/SVM-2563EB?style=flat" /> <img src="https://img.shields.io/badge/Orange-F97316?style=flat" /> <img src="https://img.shields.io/badge/Predictive%20Maintenance-059669?style=flat" />

*Individual research project (2022) · BEng Mechatronic and Robotic Engineering · The University of Sheffield · by **Lau Ling Kei***

<table>
<tr>
<td width="62%"><img src="figures/experimental-setup.jpg" alt="Experimental setup" /><br/><sub>Machining test set-up: sensors → data acquisition → PC (image: AMRC)</sub></td>
<td width="38%"><img src="figures/spindle-holder-tool.jpg" alt="Spindle, holder and tool" /><br/><sub>Spindle, holder and cutting tool (image: AMRC)</sub></td>
</tr>
</table>

</div>

---

A visual walkthrough of the project: the problem, the pipeline, the experiments and what I found.

## 1. The problem

Worn cutting tools cause scrap parts, poor surface finish and unplanned downtime. **Tool condition monitoring (TCM)** predicts wear before the tool fails.

- **Direct** methods (cameras, lasers) measure the tool itself, but they are expensive and need the machine to stop.
- **Indirect** methods learn wear from signals the machine already produces while cutting.

This project takes the **indirect, machine-learning** route.

## 2. The data

Indirect signals from milling experiments at the University of Sheffield **AMRC** (Advanced Manufacturing Research Centre), on **six cutting-tool designs** (corner radius 2.0 → 2.5 mm, 2900 RPM):

| Signal | What it tells you |
|---|---|
| **Cutting force** (feed and normal) | How hard the tool is working against the material |
| **Spindle power** | Energy drawn; it rises as the tool dulls |
| **Spindle bending moment** | Load and deflection at the tool holder |

*The raw recordings belong to AMRC and are not included. The features I extracted from them are in `data/features/`.*

## 3. The pipeline

<table>
<tr>
<td width="50%"><img src="figures/Matlab%20simulation%20procedure.png" /><br/><sub>My MATLAB pipeline</sub></td>
<td width="50%"><img src="figures/Feature%20formulas.png" /><br/><sub>Statistical features extracted from each signal</sub></td>
</tr>
</table>

1. **Load** each signal into MATLAB.
2. **Add Gaussian white noise** and repeat 100 times, to mimic shop-floor background noise and build a training set.
3. **Extract 7 statistical features**: mean, variance, standard deviation, skewness, kurtosis, standard error and sum.
4. **Split, then 10-fold cross-validate.**
5. **Select features** and **tune hyperparameters** with Bayesian optimisation (kernel scale, box constraint).
6. **Train** the classifier and **evaluate** it with confusion matrices, precision and recall, **F-measure** and **ROC / AUC**. Accuracy alone is misleading on imbalanced data.

<table>
<tr>
<td width="50%"><img src="figures/svm/Feed%20Simulation/Design%202%202.4%20Figures/2%20OBJ%20func%20model%20SVM.png" /><br/><sub>Bayesian optimisation of the SVM hyperparameters</sub></td>
<td width="50%"><img src="figures/svm/Feed%20Simulation/Design%202%202.4%20Figures/2%20Hyperplane%20SVM.png" /><br/><sub>RBF-kernel SVM decision boundary (2.4 mm design)</sub></td>
</tr>
</table>

## 4. The experiments

<img src="figures/svm/Feed%20Simulation/All%20Hyperplane%20Graphs%20SVM%20Feed%20pic.png" alt="SVM decision boundaries" width="850" />
<br/><sub>SVM decision boundaries for the six cutting-tool designs (cutting-force features)</sub>

| # | Question | How |
|---|---|---|
| **1** | Which tool design gives the most separable data? | One SVM per design, cutting-force features |
| **2** | Does combining features help? | All designs' features combined into one model |
| **3** | Which classifier suits TCM best? | **SVM vs. Random Forest vs. Naive Bayes** on all three signals |

<table>
<tr>
<td width="50%"><img src="figures/svm/Feed%20Simulation/All%20ROC%20Graphs%20SVM%20Feed%20pic.png" /><br/><sub>Experiment 1: ROC curves per design (SVM)</sub></td>
<td width="50%"><img src="figures/svm/Feed%20Simulation/All%20Confusion%20Matrix%20Graphs%20SVM%20Feed%20pic.png" /><br/><sub>Experiment 1: confusion matrices per design</sub></td>
</tr>
<tr>
<td width="50%"><img src="figures/svm/Spindle%20power%20simulation/ROC%20spindle%20power.jpg" /><br/><sub>Experiment 3: SVM on spindle power</sub></td>
<td width="50%"><img src="figures/random-forest/Spindle%20power%20simulation/ROC%20spingle%20power%20RF.jpg" /><br/><sub>Experiment 3: Random Forest on spindle power</sub></td>
</tr>
</table>

## 5. What I found

- **SVM came out on top** of the three classifiers on both accuracy and F-measure.
- **Combining features** from all designs beat any single design.
- The **2.4 mm corner-radius** design produced the most separable data.
- With deliberately heavy noise and a small dataset, this is a **method comparison** more than a production-ready model.

**Next steps I proposed:** more sensors (acoustic emission, vibration), different tool and workpiece materials, more classifiers, and a cost-versus-accuracy comparison for industry.

## Repository structure

```
matlab/         Feature extraction; SVM (V3–V7), Random Forest, Naive Bayes and linear-regression scripts
matlab/early/   First SVM prototypes
orange/         Orange Data Mining workflows for early model comparison
data/features/  Extracted statistical features (cutting force, spindle power, bending moment)
data/labels/    Class labels
figures/        Results per classifier (svm/, random-forest/, naive-bayes/) and method diagrams
docs/           Project Gantt chart
```

To run the feature-level scripts in MATLAB, use `addpath(genpath('data'))`. Scripts that start from raw signals need the AMRC data, which isn't included.

## Tech

MATLAB (Statistics and Machine Learning Toolbox: `fitcsvm` with RBF kernel and Bayesian optimisation, `fitctree`, `fitcnb`, `perfcurve`) · Orange Data Mining · Excel

## Acknowledgements

Supervised by Prof. Z. Q. Lang, with help from his research group. Experimental data courtesy of the AMRC.

## License

© 2022 Lau Ling Kei. All rights reserved. Shared for portfolio viewing only; see [LICENSE](LICENSE). The full report is available on request.
