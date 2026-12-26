# FSM-IEGO: Trust-aware Cluster Head Selection and Routing for Wireless Sensor Networks (MATLAB)

| Item | Details |
|---|---|
| Paper | Trust-aware and energy-efficient cluster head selection and routing in wireless sensor networks using FSM-IEGO optimization |
| Authors | Radhika Bellaiah (corresponding author), Naveen Thimmahanumaiah Hosur |
| Journal | International Journal of Electrical and Computer Engineering Systems (IJECES), under revision |
| Proposed method | FSM-IEGO: Improved Eel and Grouper Optimizer (IEGO) with the Fibonacci Search Method (FSM) |
| Existing methods in the code | SSA, GWO, WOA, EEFO, and also EGO and IEGO for the ablation study |
| Language | MATLAB R2020b or later |
| Input data | No external dataset. The network is generated inside the code from fixed seeds |
| Output | Run-level CSV files, summary tables and figures |
| Status of this version | Written from the description in the paper. It has not been run yet. No result file is included |
| Code DOI | [to be added] |
| Repository | [to be added] |
| License | [to be selected by the authors] |

## 1. Description

This package simulates a clustered wireless sensor network in which some nodes drop packets. FSM-IEGO selects the cluster heads (CHs) from the nodes that have enough residual energy and trust. The selected CHs send the aggregated data to the base station (BS) through trusted next hops.

The proposed method has three parts.

1. **EGO search.** Each candidate is a vector of node priorities. The eligible nodes with the highest priorities become CHs.
2. **Starvation step (IEGO).** An agent that does not improve for five updates is moved to a new position.
3. **FSM step.** When the best fitness does not improve for five iterations, the Fibonacci search refines the best candidate.

The fitness combines residual energy, trust, distance and load balance with equal weights.

## 2. Dataset Information

No external dataset is used. Node positions, malicious nodes and packet drops are generated from the seed of each run. All methods get the same nodes and the same malicious nodes for the same seed.

| Setting | Scenario 1 | Scenario 2 | Scenario 3 |
|---|---|---|---|
| Area | 100 m x 100 m | 100 m x 100 m | 1000 m x 1000 m |
| Initial energy of a node | 0.5 J | 0.3 J | 1 J |
| Packet size | 4000 bits | 512 bytes | 500 bytes |
| Rounds | 100 | 50 | 1000 |

Run `r` uses the seed `1000 + r`. So 30 runs use the seeds 1001 to 1030, which are the seeds given in the paper for the ablation study.

## 3. Code Information

| Folder or file | Content |
|---|---|
| `setup_paths.m` | Adds the folders to the MATLAB path and creates `results/` |
| `smoke_test.m` | Short check of the installation |
| `main_run_all.m` | Runs all experiments |
| `config/` | All settings. `[P]` is a value from the paper and `[A]` is an assumption of this package |
| `src/` | Network, energy, trust, fitness, routing, simulation, metrics and plots |
| `optimizers/` | EGO, IEGO and FSM-IEGO (`opt_ego.m`, `fibonacci_search.m`), SSA, GWO, WOA and EEFO |
| `stats/` | Paired tests, effect size and Holm correction |
| `experiments/` | One script for each table or figure |

| Script | Paper item | Setting |
|---|---|---|
| `table04_ablation.m` | Table 4 | EGO, IEGO, FSM-IEGO; 150 nodes; 100 rounds |
| `table05_runtime.m` | Table 5 | Five methods; 100 nodes; execution time |
| `table06_statistics.m` | Table 6 | Five methods; 100 nodes; 50 rounds |
| `table07_attack.m` | Table 7 | FSM-IEGO; 10%, 20%, 30% malicious nodes; constant and on-off attack |
| `table09_lifetime.m` | Table 9 | FSM-IEGO; 100 and 200 nodes; until all nodes are dead |
| `table10_scenario3.m` | Table 10 | FSM-IEGO; 100 to 500 nodes; Scenario 3 |
| `table11_scenario2.m` | Table 11 | FSM-IEGO; 50 to 200 nodes; Scenario 2 |
| `table12_scenario1.m` | Table 12 | FSM-IEGO; 100 to 500 nodes; Scenario 1 until all nodes are dead |
| `table13_methods.m` | Table 13, Figs. 4-8 | Five methods; 50, 100 and 150 nodes |
| `fig09_convergence.m` | Fig. 9 | EGO, IEGO, FSM-IEGO; 150 nodes; first round |

The values of TICOA, TIOCHR, HZ-BFOA and TSRP in the paper are taken from their published articles [1]-[4]. This code does not produce them.

## 4. Usage Instructions

1. Extract the package and open the folder `FSM-IEGO-WSN` in MATLAB.
2. Add the folders to the path:

   ```matlab
   setup_paths
   ```
3. Check the installation:

   ```matlab
   smoke_test
   ```
4. Run one experiment, first with 2 runs and then with 30 runs:

   ```matlab
   table04_ablation(2)
   table04_ablation
   ```
5. Run everything:

   ```matlab
   main_run_all
   ```

The files are saved in these folders:

- `results/raw/`: one line for each run and checkpoint, with its seed
- `results/tables/`: mean and SD of each table, and the statistical tests
- `results/figures/`: PNG figures at 600 dpi

A new start of the same script replaces its old files. The lifetime experiments and Scenario 3 take much longer than the others, because each round has 1,000 fitness evaluations.

To change a setting, edit `config/config_common.m` or `config/config_scenario.m`.

## 5. Requirements

- MATLAB R2020b or later
- Statistics and Machine Learning Toolbox (`signrank`, `ttest`, `tinv`, `iqr`)
- No GPU and no parallel toolbox

The paper gives an Intel Core i7 system with 16 GB RAM and Windows 10 for the MATLAB evaluation. The execution times will change with the computer. The paper gives a C simulator for Table 4 and Fig. 9, so the times and the random numbers of this MATLAB package will be different from that simulator.

## 6. Methodology

### 6.1 Flow of one round

1. Compute the trust of each node from its last 50 forwarding events.
2. Keep the nodes with trust of at least 0.5 and energy of at least 10% of the initial energy.
3. Select the CHs with the optimization method.
4. Join each node to its nearest CH.
5. Collect and aggregate the member packets at the CH.
6. Send the aggregated packet to the BS through the best eligible relay CHs. Use direct transmission when there is no relay.
7. Update the energy, the trust and the metrics.

### 6.2 Equations and files

| Part of the paper | Equations | File |
|---|---|---|
| Radio energy model | (1)-(4) | `radio_tx.m`, `radio_rx.m`, `simulate_network.m` |
| Priority vector to CHs | (5), (6) | `decode_heads.m`, `select_heads.m` |
| EGO search | (7)-(20) | `opt_ego.m` |
| Fibonacci search | (21)-(26), (39), (40) | `fibonacci_search.m`, `opt_ego.m` |
| Fitness | (29), (30), (34), (36)-(38) | `ch_fitness.m` |
| Trust and eligibility | (31)-(33) | `NetworkState.m` |
| Control messages | (35) | `setup_clusters.m` |
| Next-hop routing | (41) | `find_route.m` |
| Metrics | (42)-(50) | `metrics_at_round.m` |

### 6.3 Main settings from the paper

| Setting | Value |
|---|---|
| CH ratio | 0.05 |
| Population and maximum iterations | 10 and 100 |
| Fitness evaluations for one optimization | 1,000 for every method, FSM included |
| Stagnation limit and FSM interval | 5 iterations and 0.25 |
| Fitness and routing weights | 0.25 each |
| Communication range | 30 m |
| Control packet and data rate | 200 bits and 500 kbps |
| Attack | 10% malicious nodes with drop probability 0.8 |

### 6.4 Assumptions

The paper does not give the points below. This package uses the following values. They can change the results.

| Point | Used in this package |
|---|---|
| BS position in Scenarios 2 and 3 | Centre of the area |
| Constant `b` in Eq. (17) | 1 |
| Fibonacci index `k` | 8, so one FSM call uses 8 evaluations |
| Small constant in the trust equations | 1e-9 |
| Trust of a node | Events from all observers are kept in one window for each node |
| Switch between EGO exploration and exploitation | Exploration when \|2a·rand − a\| is 1 or more |
| Packet loss of a normal link | 0 |
| Direct transmission to the BS | Allowed at any distance when the CH has enough energy |
| Buffered packet | Tried again for 5 rounds and then counted as lost |
| On-off attack | 10 rounds on and 10 rounds off, with drop probability 0.8 in the on rounds |
| Control packets | One CH message, one join reply for each member and one route message for each hop |
| Delay | Transmission time of each hop and waiting time in the buffer; queueing is not included |
| No eligible CH | Alive nodes send directly to the BS |
| Malicious nodes in Tables 5, 6 and 9-12 | 10% with drop probability 0.8 |
| Seeds outside the ablation study | Same seeds, 1001 to 1030 |
| SSA, GWO, WOA and EEFO | Standard forms from their original articles [5]-[8] |

### 6.5 Statistical analysis

The methods are compared over the same seeds. The scripts give the mean difference (existing method minus FSM-IEGO), its 95% confidence interval, the Wilcoxon signed-rank test with Holm correction, the paired t-test and Cohen's d with the pooled SD. The detection rates are given for all malicious nodes, and TPR also for the malicious nodes with at least 10 observations.

## 7. Citations

If you use this code, please cite the paper:

> R. Bellaiah and N. T. Hosur, "Trust-aware and energy-efficient cluster head selection and routing in wireless sensor networks using FSM-IEGO optimization," International Journal of Electrical and Computer Engineering Systems. [volume, pages, year and DOI to be added after publication]

Articles of the existing methods:

1. N. K. Shinde and V. H. Patil, "Secured and Energy Efficient Cluster Based Routing in WSN via Hybrid Optimization Model, TICOA," Sustainable Computing: Informatics and Systems, Vol. 44, 2024, p. 101052, doi: 10.1016/j.suscom.2024.101052.
2. S. S. Babu and N. Geethanjali, "Lifetime Improvement of Wireless Sensor Networks by Employing Trust Index Optimized Cluster Head Routing (TIOCHR)," Measurement: Sensors, Vol. 32, 2024, p. 101068, doi: 10.1016/j.measen.2024.101068.
3. R. K. Godi, P. Santhosh Reddy, N. Shobha, B. V. Bhoothpur, and A. Das, "A Highly Secure and Stable Energy Aware Multi-Objective Constraints-based Hybrid Optimization Algorithms for Effective Optimal Cluster Head Selection and Routing in Wireless Sensor Networks," Peer-to-Peer Networking and Applications, Vol. 18, No. 2, 2025, p. 97, doi: 10.1007/s12083-025-01918-9.
4. Y. Bai, Y. Xue, J. Meng, and X. Zhang, "TSRP: A Novel Trust-Based and Energy-Aware Secure Routing Protocol for Resource-Constrained Wireless Sensor Networks," Journal of the Institution of Engineers (India): Series B, Vol. 106, No. 5, 2024, pp. 1401-1413, doi: 10.1007/s40031-024-01158-0.
5. S. Mirjalili et al., "Salp Swarm Algorithm: A bio-inspired optimizer for engineering design problems," Advances in Engineering Software, Vol. 114, 2017, pp. 163-191.
6. S. Mirjalili, S. M. Mirjalili, and A. Lewis, "Grey Wolf Optimizer," Advances in Engineering Software, Vol. 69, 2014, pp. 46-61.
7. S. Mirjalili and A. Lewis, "The Whale Optimization Algorithm," Advances in Engineering Software, Vol. 95, 2016, pp. 51-67.
8. W. Zhao et al., "Electric eel foraging optimization," Expert Systems with Applications, Vol. 238, 2024, p. 122200, doi: 10.1016/j.eswa.2023.122200.
9. A. Mohammadzadeh and S. Mirjalili, "Eel and grouper optimizer: a nature-inspired optimization algorithm," Cluster Computing, 2024.

## 8. License

[To be selected by the authors before the upload. Add the LICENSE file with the same choice.]
