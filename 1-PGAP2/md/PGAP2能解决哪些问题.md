# PGAP2 功能问答手册

## 一、简介
PGAP2（Pan-Genome Analysis Pipeline 2）是一款用于微生物泛基因组分析的综合工具，能够高效识别同源基因、构建泛基因组结构、分析遗传多样性等。以下是针对新手用户的常见问题解答。

---

## 二、功能问答

### Q: PGAP2 是什么工具？主要用于解决什么问题？
A: PGAP2 是一个专门用于微生物泛基因组分析的管道工具，主要用于：
- 识别不同菌株之间的同源基因
- 构建泛基因组结构（核心基因、壳基因、云基因）
- 进行系统发育树构建
- 分析群体结构
- 评估基因组质量
- 进行遗传多样性分析（如 Tajima's D 检验）

### Q: 如果我需要获得数据中有多少个 core genome、cloud genome、shell genome，需要运行什么分析？
A: 需要运行**主分析模块**获取泛基因组结构信息。
1. 执行主分析命令：`pgap2 main -i 输入目录 -o 输出目录`
2. 结果查看：主分析完成后，在输出目录中查找 `pgap2.partition.summary_statistics.txt` 文件，其中包含核心基因（core）、壳基因（shell）、云基因（cloud）的数量和比例统计。

### Q: 如何使用 PGAP2 构建基于核心基因的系统发育树？
A: 需要使用**后处理模块中的 singletree 工具**。
1. 确保已完成主分析并生成相关文件
2. 执行命令：`pgap2 post singletree --indir 主分析输出目录 --outdir 输出目录`
3. 默认会生成基于单拷贝核心基因的系统发育树，支持使用 mafft/muscle/tcoffee 进行多序列比对，使用 FastTree/RAxML/IQ-TREE 构建树。

### Q: 如何使用 PGAP2 进行群体结构分析？
A: 需要使用**后处理模块中的 baps 工具**。
1. 确保已完成主分析并生成相关文件
2. 执行命令：`pgap2 post baps --indir 主分析输出目录 --outdir 输出目录`
3. 该模块会进行重组推断、区域屏蔽，并使用 fastBAPS 进行群体结构分析。

### Q: 如何识别不同菌株之间的同源基因？
A: 需要运行**主分析模块**。
1. 执行命令：`pgap2 main -i 输入目录 -o 输出目录`
2. 结果查看：
   - 同源基因分组信息存储在 `pgap2.partition.gene_content.detail.tsv` 文件中
   - 基因存在-缺失变异矩阵存储在 `pgap2.partition.gene_content.pav` 文件中

### Q: 如何评估输入基因组的质量？
A: 需要运行**预处理模块**。
1. 执行命令：`pgap2 prep -i 输入目录 -o 输出目录`
2. 结果查看：
   - `preprocess.stat.tsv`：包含每个菌株的基因完整性、序列长度、GC 含量等信息
   - `pgap2.preprocess.html`：交互式可视化报告，展示基因组质量、ANI 值、异常菌株等信息

### Q: 如何分析泛基因组的开放或闭合性质？
A: 需要使用**后处理模块中的 profile 或 stat 工具**。
1. 使用 profile 模块：`pgap2 post profile --pav 泛基因组矩阵文件 --outdir 输出目录`
2. 结果查看：在输出目录的 `postprocess_profile.html` 文件中，会分析泛基因组是否为开放（open）或闭合（closed），并解释其生物学意义。

### Q: 如何处理插入序列对分析结果的影响？
A: 在**主分析模块**中可以指定参数处理插入序列。
1. 执行命令时添加 `--ins` 或 `-n` 参数：`pgap2 main -i 输入目录 -o 输出目录 --ins`
2. 该参数会忽略插入序列对同源基因识别的影响，通过合并高度相似序列来避免插入序列导致的簇分裂。

### Q: 如何获得基因存在-缺失变异矩阵？
A: 需要运行**主分析模块**。
1. 执行命令：`pgap2 main -i 输入目录 -o 输出目录`
2. 结果文件：`pgap2.partition.gene_content.pav` 包含基因存在-缺失变异矩阵，可以用于后续的统计分析。

### Q: 如何可视化泛基因组分析结果？
A: PGAP2 提供多种可视化方法：
1. **预处理阶段**：`pgap2.preprocess.html` 交互式报告
2. **主分析阶段**：生成的结果文件可用于第三方工具可视化
3. **后处理阶段**：
   - `postprocess_profile.html`：统计分析可视化报告
   - `pgap2.postprocess_profile.pdf`：泛基因组曲线等矢量图
   - `pgap2.postprocess_stat_para.pdf`：旁系同源基因分布等图表

---

## 三、开始使用
1. 安装 PGAP2 及其依赖：推荐使用 conda 环境
2. 准备符合要求的输入文件（支持 GFF/FASTA/GenBank 格式）
3. 运行预处理模块检查数据质量
4. 运行主分析构建泛基因组
5. 使用后处理模块进行下游分析

更多详细信息请查看 PGAP2 官方文档或脚本中的注释说明。
