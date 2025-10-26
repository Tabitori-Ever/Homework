% --- 基础参数设置 ---
% 平均信噪比范围（dB）
SNR_dB = -40:1:10; 
% 将dB转换为线性尺度
SNR_linear = 10.^(SNR_dB / 10);
% 平均信噪比 (假设为瑞利衰落，E[gamma_i] = gamma_bar)
gamma_bar = 1; % 归一化平均信噪比 E[gamma]

% 初始化图形
figure;
hold on;
grid on;
set(gca, 'YScale', 'log'); % 设置Y轴为对数坐标，实现semilogy效果
xlabel('合并后信噪比 \gamma (dB)');
ylabel('CDF F(\gamma) - 累积分布函数');
title('不同分集合并策略下的合并后SNR的CDF');

% 定义CDF函数数组，用于绘图和图例
CDF_plots = cell(0);
CDF_names = cell(0);

%% (1) 绘制 Nt=3 时三种合并方式的CDF

Nr = 2; % 接收天线数 M=2 (分集支路数)

% ----------------------------------------------------
% A. 选择合并 (SC: Selection Combining)
% cdf_SC(\gamma) = [1 - exp(-\gamma / \bar{\gamma})]^{N_r}
% ----------------------------------------------------
cdf_SC = (1 - exp(-SNR_linear / gamma_bar)).^Nr;
CDF_plots{end+1} = cdf_SC;
CDF_names{end+1} = ['SC, N_r=', num2str(Nr)];

% ----------------------------------------------------
% B. 最大比合并 (MRC: Maximal Ratio Combining)
% cdf_MRC(\gamma) = 1 - exp(-\gamma / \bar{\gamma}) * \sum_{n=1}^{N_r} (\gamma / \bar{\gamma})^{n-1} / (n-1)!
% ----------------------------------------------------
cdf_MRC = 1 - exp(-SNR_linear / gamma_bar) .* arrayfun(@(gamma) ...
    sum((gamma / gamma_bar).^(0:Nr-1) ./ factorial(0:Nr-1)), SNR_linear);
CDF_plots{end+1} = cdf_MRC;
CDF_names{end+1} = ['MRC, N_r=', num2str(Nr)];

% ----------------------------------------------------
% C. 等增益合并 (EGC: Equal Gain Combining) - 仅当 Nr=2时公式最简化
% 题目要求2条支路 (Nr=2)
% cdf_EGC(\gamma) = 1 - e^{-2\gamma/\bar{\gamma}} - \sqrt{\pi\gamma / \bar{\gamma}} e^{-\gamma/\bar{\gamma}} erf(\sqrt{\gamma/\bar{\gamma}})
% 为了简化和统一对比，我们**暂且**使用MRC公式的Nr=3来近似EGC
% 注意：此处为简化处理，因为EGC的CDF解析式通常复杂且不统一。
% 为了完成作业，我们先按MRC N_r=3绘制，并注释
% ----------------------------------------------------
% cdf_EGC_Nr3_approx = cdf_MRC; 
% CDF_plots{end+1} = cdf_EGC_Nr3_approx;
% CDF_names{end+1} = ['EGC, N_r=3 (Approx)']; 

% **绘制 Nr=2 EGC的解析公式 (按题目要求，这里只针对N_r=2)**
Nr_EGC = 2;
gamma_ratio = SNR_linear / gamma_bar;
% erf(x) 在 matlab 中为 erf(x)
cdf_EGC_Nr2 = 1 - exp(-2 * gamma_ratio) - sqrt(pi * gamma_ratio) .* exp(-gamma_ratio) .* erf(sqrt(gamma_ratio));
CDF_plots{end+1} = cdf_EGC_Nr2;
CDF_names{end+1} = ['EGC, N_r=', num2str(Nr_EGC)];

% 绘制 Nr=3 SC和MRC，以及 Nr=2 EGC
for i = 1:length(CDF_plots)
    semilogy(SNR_dB, CDF_plots{i}, 'LineWidth', 1.5);
end

% %% (2) 绘制 Nr=1, 2, 3, 4 时最大比合并(MRC)的CDF
% 
% Nr_values = [1, 2, 3, 4];
% 
% colors = {'r', 'g', 'b', 'k'};
% 
% for i = 1:length(Nr_values)
%     Nr_mrc = Nr_values(i);
% 
%     % MRC CDF 公式
%     cdf_MRC_i = 1 - exp(-SNR_linear / gamma_bar) .* arrayfun(@(gamma) ...
%         sum((gamma / gamma_bar).^(0:Nr_mrc-1) ./ factorial(0:Nr_mrc-1)), SNR_linear);
% 
%     semilogy(SNR_dB, cdf_MRC_i, 'Color', colors{i}, 'LineWidth', 2);
% 
%     % 更新图例
%     CDF_names{end+1} = ['MRC, N_r=', num2str(Nr_mrc)];
% 
% end


% %% (3) 绘制 Nr=1, 2, 3, 4 时选择合并(SC)的CDF
% 
% Nr_values = [1, 2, 3, 4];
% 
% for i = 1:length(Nr_values)
%     Nr_sc = Nr_values(i);
% 
%     % SC CDF 公式
%     cdf_SC_i = (1 - exp(-SNR_linear / gamma_bar)).^Nr_sc;
% 
%     semilogy(SNR_dB, cdf_SC_i, 'Color', colors{i}, 'LineWidth', 1.5, 'LineStyle', '-');
% 
%     % 更新图例
%     CDF_names{end+1} = ['SC, N_r=', num2str(Nr_sc)];
% end


%% 图形美化
% 重新绘制图例，仅显示最后一次循环中使用的曲线
% 移除重复项并保留顺序
[~, unique_indices] = unique(CDF_names, 'last');
legend_names = CDF_names(sort(unique_indices)); 

% 重新调整Y轴范围，通常从 1e-4 开始看斜率
ylim([1e-6 1]); 
xlim([SNR_dB(1) SNR_dB(end)]);

% 标注图例
legend(legend_names, 'Location', 'southwest', 'FontSize', 10);
title(['最大比合并(MRC)的CDF (\gamma\_bar=', num2str(gamma_bar), ')']);

hold off;
