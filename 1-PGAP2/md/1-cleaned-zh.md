# PGAP2 泛基因组分析脚本文档

## 脚本概述

本脚本用于运行 PGAP2 (Pan-Genome Analysis Pipeline 2) 泛基因组分析，包含预处理、主分析和后处理等完整流程。

## 输入目录和文件格式

输入目录包含所有基因组和注释文件。

PGAP2 支持多种输入格式：
1. 与 Prokka 输出格式相同的 GFF 文件
2. GFF 文件及其对应的基因组 FASTA 文件（分开存放）
3. GenBank 平面文件（GBFF）
4. 仅基因组 FASTA 文件（需要 --reannot 参数）

不同格式的输入文件可以混合存放在一个输入目录中。
PGAP2 将根据文件的前缀和后缀识别并处理它们。

## 主要分析命令

```bash
pgap2 main -i inputdir/ -o outputdir/
```

## 预处理

PGAP2 在预处理步骤中执行质量检查和可视化。
生成交互式 HTML 文件和相应的矢量图，帮助用户了解输入数据。
输入数据和预对齐结果存储为 pickle 文件，用于快速重启相同的计算步骤。

```bash
pgap2 prep -i inputdir/ -o outputdir/
```

## 后处理

PGAP2 执行后处理流程，集成了各种子模块：
- 统计分析
- 单拷贝基因树构建
- 群体结构分析
- Tajima's D 检验

后处理通用命令格式：
```bash
pgap2 post [子模块] [参数] -i inputdir/ -o outputdir/
```
注意：inputdir 是 main 模块的输出目录。

使用 PAV 文件独立进行统计分析：
```bash
pgap2 post profile --pav your_pav_file -o outputdir/
```

## 核心分析概念（参考用）

PGAP2 的核心思想是基于基因相似性和共线性网络对同源基因进行初步聚类。
随后利用内部特征优化这些聚类，解决了相似性和共线性硬阈值在处理高度可变聚类时的局限性。

PGAP2 维护两个网络来识别同源基因：
1. 基因身份网络：描述基因之间的序列相似性
2. 基因共线性网络：描述基因之间的相邻距离

分析工作流包括：
- 网络构建（相似性和共线性）
- 解决 "粘性" 节点问题
- 网络关联以识别候选聚类
- 基于多样性、连通性和双向最佳匹配（BBH）标准优化聚类
- 处理插入序列的影响

## Partition 模块（详细说明）

主要功能：识别同源基因
快速开始：
```bash
pgap2 main --indir your.input_file.dir --outdir .
```

### 主模块参数：
- `--indir/-i`: 输入目录（必填）
- `--outdir/-o`: 输出目录
- `--dup_id`: 最近复制事件的最大一致性（默认：0.99）
- `--orth_id`: 相似泛聚类之间的最大一致性（默认：0.98）
- `--para_id`: 旁系同源基因一致性阈值（默认：0.7）
- `--exhaust_orth/-e`: 彻底拆分旁系同源基因
- `--sensitivity`: 聚类灵敏度（soft/moderate/strict，默认：strict）
- `--ins/-n`: 忽略插入序列的影响
- `--accurate/-a`: 对旁系同源基因分区应用双向检查
- `--retrieve/-r`: 检索可能缺失的注释基因
- `--threads/-t`: 线程数（默认：8）
- `--LD`: 基因长度差异比例最小值（默认：0.6）
- `--AS`: 较短序列的覆盖率（默认：0.6）
- `--AL`: 较长序列的覆盖率（默认：0.6）
- `--evalue`: 比对工具的 E-value 阈值（默认：1e-05）
- `--aligner`: 使用的比对工具（diamond/blastp，默认：diamond）
- `--clust_method`: 聚类方法（cdhit/mmseqs2，默认：cdhit）
- `--radius`: 搜索区域半径（默认：3）
- `--min_falen/-m`: 最小蛋白质长度（默认：20）
- `--gcode`: 遗传密码（默认：11，适用于细菌）
- `--annot`: 使用 Prodigal 重新注释基因组（默认：False）
- `--verbose/-v`: 详细输出
- `--debug/-D`: 调试模式
- `--disable`: 禁用进度条

### 主模块输出文件：
- `total.involved_annot.tsv`: 注释信息
- `total.involved_prot.fa`: 蛋白质序列
- `pgap2.partition.summary_statistics.txt`: 泛基因组群统计结果
- `pgap2.partition.gene_content.detail.tsv`: 带注释的分区结果
- `pgap2.partition.gene_content.pav`: 存在-缺失变异矩阵
- `pgap2.partition.gene_content.csv`: 基因含量矩阵
- `pgap2.partition.map.gml`: 泛基因组图谱
- `basic.pkl`: 用于快速重启的二进制文件
- `partition.log`: 运行日志

## 后处理模块

### Profile 模块（统计分析）
```bash
pgap2 post profile --pav your.pav.file --outdir .
```

### Stat 模块（扩展统计分析）
```bash
pgap2 post stat --indir your.main_result.dir --outdir .
```

### SingleTree 模块（系统发育树构建）
```bash
pgap2 post singletree --indir your.main_result.dir --outdir .
```

### BAPS 模块（群体结构分析）
```bash
pgap2 post baps --indir your.main_result.dir --outdir .
```

### Tajima's D 模块（遗传多样性分析）
```bash
pgap2 post tajimas_d --indir your.main_result.dir --outdir .
```
