%% 第二周交付：时变时延与事件触发脚本
% 这个程序目前有几个问题：
% 缺少真实状态数据，现在用ai生成的模拟数据运行结果和论文有比较大的差异
% 其次是d(k)会超出上界的问题，因为论文中的d(k)定义为分段函数，我为了简化和方便调试直接用
% 了d(k)=k-k1，实际上的事件触发逻辑应该没有问题
clear; clc; close all;
%% ==================== 1. 参数配置 ====================
fprintf('========== 网络时延与事件触发模块初始化 ==========\n');
% 基础采样参数
T = 0.1;                % 采样周期 (s)
total_samples = 50;     % 总采样点数 
t = 0:T:(total_samples-1)*T;  % 时间序列
% 时延参数
tau_tilde = 2;          % 最大传输时延
tau_M = 1 + tau_tilde;  % 最大时延上界
% 事件触发参数
epsilon = 0.6;         
% 可选测试值: 0, 0.1, 0.3, 0.6 
% 状态维度 
n_state = 4;
Phi = eye(n_state);     % 权重矩阵
fprintf('采样周期 T = %.2f s\n', T);
fprintf('最大时延 τ̃ = %d 个采样周期\n', tau_tilde);
fprintf('事件触发阈值 ε = %.1f\n', epsilon);
fprintf('状态维度 n = %d\n\n', n_state);
%% ==================== 2. 时变时延生成模块 ====================
fprintf('========== 生成时变时延序列 ==========\n');
tau_sequence = randi([0, tau_tilde], 1, total_samples);
fprintf('时延范围: [0, %d] 采样周期\n', tau_tilde);
fprintf('平均时延: %.2f 采样周期\n\n', mean(tau_sequence));
%% ==================== 3. 事件触发判断模块 ====================
fprintf('========== 事件触发模拟 ==========\n');
% 初始化
trigger_flags = zeros(1, total_samples);  % 触发标记: 1=触发, 0=不触发
trigger_instants = [];                     % 触发时刻集合
release_intervals = [];                    % 触发间隔
last_trigger_idx = 1;                      % 上一次触发的索引 k_l
trigger_flags(1) = 1;                     
trigger_instants = [trigger_instants, 1];
% 模拟状态数据 (实际使用时由建模组提供真实状态)
x_history = zeros(n_state, total_samples);
for k = 1:total_samples
    x_history(:,k) = [0.05*exp(-0.1*k)*sin(0.5*k);
                      -0.03*exp(-0.08*k)*cos(0.4*k);
                       0.02*exp(-0.12*k)*sin(0.3*k);
                      -0.01*exp(-0.09*k)*cos(0.35*k)];
end
% 逐点判断事件触发
for k = 2:total_samples
    x_current = x_history(:, k);
    x_last_trigger = x_history(:, last_trigger_idx);
    % 计算误差
    error_vec = x_current - x_last_trigger;
    % 事件触发条件判断
    left_side = error_vec' * Phi * error_vec;
    right_side = epsilon * x_current' * Phi * x_current;
    if left_side > right_side
        % 触发传输
        trigger_flags(k) = 1;
        trigger_instants = [trigger_instants, k];
        release_intervals = [release_intervals, k - last_trigger_idx];
        last_trigger_idx = k;
    end
end

% 统计信息
trigger_count = sum(trigger_flags);
transmission_rate = trigger_count / total_samples * 100;
fprintf('总采样点数: %d\n', total_samples);
fprintf('事件触发次数: %d\n', trigger_count);
fprintf('数据传输率: %.1f %%\n', transmission_rate);
fprintf('平均触发间隔: %.2f 采样周期\n\n', mean(release_intervals));
%% ==================== 4. 时延函数 d(k) 计算 ====================
fprintf('========== 计算时延函数 d(k) ==========\n');
d_k = zeros(1, total_samples);
current_trigger_idx = 1;
for k = 1:total_samples
    % 找到当前时刻所属的触发区间
    while current_trigger_idx < length(trigger_instants) && ...
          k >= trigger_instants(current_trigger_idx + 1) + tau_sequence(min(trigger_instants(current_trigger_idx + 1), end))
        current_trigger_idx = current_trigger_idx + 1;
    end
    k_l = trigger_instants(current_trigger_idx);
    d_k(k) = k - k_l;
end
fprintf('d(k) 范围: [%.1f, %.1f] 采样周期\n', min(d_k), max(d_k));
fprintf('理论上界 τ_M = %.1f 采样周期\n\n', tau_M);
%% ==================== 5. 零阶保持(ZOH)输出 ====================
fprintf('========== 生成ZOH保持信号 ==========\n');
% 控制器端接收的状态
x_delayed = zeros(n_state, total_samples);
last_received_idx = 1;
for k = 1:total_samples
    % 检查是否有新的触发包到达
    for l = 1:length(trigger_instants)
        trigger_k = trigger_instants(l);
        arrive_k = trigger_k + tau_sequence(min(trigger_k, total_samples));
        
        if arrive_k == k
            % 数据包到达，更新
            x_delayed(:, k) = x_history(:, trigger_k);
            last_received_idx = trigger_k;
        elseif k > arrive_k && trigger_k > last_received_idx
            % 保持上一次的值
            x_delayed(:, k) = x_history(:, last_received_idx);
        end
    end
    if k == 1
        x_delayed(:, k) = x_history(:, 1);
    elseif all(x_delayed(:, k) == 0)
        x_delayed(:, k) = x_delayed(:, k-1);
    end
end
fprintf('零阶保持信号生成完成\n\n');
%% ==================== 6. 可视化 ====================
fprintf('========== 绘制结果图 ==========\n');
figure('Name', '事件触发与时延分析', 'Position', [100, 100, 1000, 800]);
% 子图1: 状态响应与触发时刻
subplot(3,1,1);
plot(1:total_samples, x_history(1,:), 'b-', 'LineWidth', 1.2);
hold on;
% 标记触发时刻
trigger_x = trigger_instants;
trigger_y = x_history(1, trigger_instants);
stem(trigger_x, trigger_y, 'r', 'filled', 'LineStyle', 'none');
title('状态 Δf 响应与事件触发时刻');
xlabel('采样时刻 k');
ylabel('Δf (p.u.)');
legend('状态曲线', '触发时刻');
grid on;
% 子图2: 触发间隔
subplot(3,1,2);
stem(trigger_instants(2:end), release_intervals, 'b', 'filled');
title('触发间隔分布 (Release Intervals)');
xlabel('采样时刻 k');
ylabel('触发间隔 (采样周期)');
ylim([0, max(release_intervals)+1]);
grid on;
% 子图3:d(k)
subplot(3,1,3);
plot(1:total_samples, d_k, 'b-', 'LineWidth', 1.2);
hold on;
yline(tau_M, 'r--', 'τ_M 上界');
title('时延函数 d(k) 变化');
xlabel('采样时刻 k');
ylabel('d(k) (采样周期)');
legend('d(k)', '理论上界 τ_M');
grid on;
%% ==================== 7. 统计输出表格 ====================
fprintf('\n========== 通信统计汇总 ==========\n');
fprintf('触发参数ε\t触发次数\t传输率\t\t平均间隔\n');
fprintf('---------\t--------\t------\t\t--------\n');
fprintf('%.1f\t\t%d\t\t%.1f%%\t\t%.2f\n', epsilon, trigger_count, transmission_rate, mean(release_intervals));
