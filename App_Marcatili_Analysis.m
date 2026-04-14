%% ========================================================================
%  PROGRAMA PARA ANÁLISE DO MÉTODO DE MARCATILI
%  ========================================================================
%  Este programa calcula e visualiza a distribuição do campo elétrico
%  para guias de onda ópticos retangulares usando o método de Marcatili.
%  
%  Data: 13/04/2026
%  ========================================================================

function App_Marcatili_Analysis()
    
    % ====================================================================
    %  MODO INTERATIVO - ENTRADA DE PARÂMETROS PELO USUÁRIO
    % ====================================================================
    
    fprintf('\n');
    fprintf('================================================================\n');
    fprintf('   MÉTODO DE MARCATILI - ANÁLISE DE GUIAS DE ONDA ÓPTICOS\n');
    fprintf('================================================================\n');
    fprintf('\n');
    
    % Entrada dos parâmetros do guia de onda
    fprintf('--- PARÂMETROS GEOMÉTRICOS DO GUIA ---\n');
    
    % Largura do núcleo (2a) - com validação
    while true
        largura = input('Largura total do núcleo no eixo x (2a) em micrômetros [padrão: 4.0]: ');
        if isempty(largura)
            largura = 4.0;
        end
        if largura > 0
            break;
        else
            fprintf('Erro: A largura deve ser um valor positivo. Tente novamente.\n');
        end
    end
    a = (largura / 2) * 1e-6;  % Meia-largura em metros
    
    % Altura do núcleo (2b)
    while true
        altura = input('Altura total do núcleo no eixo y (2b) em micrômetros [padrão: 4.0]: ');
        if isempty(altura)
            altura = 4.0;
        end
        if altura > 0
            break;
        else
            fprintf('Erro: A altura deve ser um valor positivo. Tente novamente.\n');
        end
    end
    b = (altura / 2) * 1e-6;  % Meia-altura em metros
    
    fprintf('\n--- PARÂMETROS ÓPTICOS ---\n');
    
    % Comprimento de onda
    while true
        lambda_um = input('Comprimento de onda em micrômetros [padrão: 1.55]: ');
        if isempty(lambda_um)
            lambda_um = 1.55;
        end
        if lambda_um > 0
            break;
        else
            fprintf('Erro: O comprimento de onda deve ser positivo. Tente novamente.\n');
        end
    end
    lambda = lambda_um * 1e-6;  % Comprimento de onda em metros
    
    % Índice de refração do núcleo
    while true
        n1 = input('Índice de refração do núcleo [padrão: 1.5]: ');
        if isempty(n1)
            n1 = 1.5;
        end
        if n1 > 0
            break;
        else
            fprintf('Erro: O índice deve ser positivo. Tente novamente.\n');
        end
    end
    
    % Índice de refração do revestimento
    while true
        n2 = input('Índice de refração do revestimento [padrão: 1.4]: ');
        if isempty(n2)
            n2 = 1.4;
        end
        if n2 > 0 && n2 < n1
            break;
        elseif n2 >= n1
            fprintf('Erro: O índice do revestimento deve ser menor que o do núcleo (n2 < n1).\n');
        else
            fprintf('Erro: O índice deve ser positivo. Tente novamente.\n');
        end
    end
    
    fprintf('\n--- PARÂMETROS DO MODO ---\n');
    
    % Número do modo na direção x (p)
    while true
        m = input('Número do modo na direção x (p) [padrão: 0]: ');
        if isempty(m)
            m = 0;
        end
        if m >= 0 && fix(m) == m
            break;
        else
            fprintf('Erro: O número do modo deve ser um inteiro não negativo.\n');
        end
    end
    
    % Número do modo na direção y (q)
    while true
        n_modo = input('Número do modo na direção y (q) [padrão: 0]: ');
        if isempty(n_modo)
            n_modo = 0;
        end
        if n_modo >= 0 && fix(n_modo) == n_modo
            break;
        else
            fprintf('Erro: O número do modo deve ser um inteiro não negativo.\n');
        end
    end
    
    % Tipo de polarização
    fprintf('\n--- TIPO DE POLARIZAÇÃO ---\n');
    fprintf('1 - Modo TE (E_{pq}^x) - Campo elétrico polarizado em x\n');
    fprintf('2 - Modo TM (E_{pq}^y) - Campo elétrico polarizado em y\n');
    while true
        polarizacao = input('Escolha a polarização [padrão: 1]: ');
        if isempty(polarizacao)
            polarizacao = 1;
        end
        if polarizacao == 1 || polarizacao == 2
            break;
        else
            fprintf('Erro: Escolha 1 para TE ou 2 para TM.\n');
        end
    end
    
    % Resolução da malha
    fprintf('\n--- RESOLUÇÃO DA MALHA ---\n');
    resolucao = input('Número de pontos por eixo (recomendado: 201-401) [padrão: 301]: ');
    if isempty(resolucao)
        resolucao = 301;
    end
    if resolucao < 50
        resolucao = 50;
        fprintf('Ajustando resolução mínima para 50 pontos.\n');
    end
    
    % Fator de extensão da janela de visualização
    extensao = input('Fator de extensão da janela de visualização (1.5-3.0) [padrão: 2.5]: ');
    if isempty(extensao)
        extensao = 2.5;
    end
    if extensao < 1.2
        extensao = 1.2;
        fprintf('Ajustando fator de extensão mínimo para 1.2.\n');
    end
    if extensao > 4.0
        extensao = 4.0;
        fprintf('Ajustando fator de extensão máximo para 4.0.\n');
    end
    
    % ====================================================================
    %  CÁLCULOS INICIAIS
    % ====================================================================
    
    fprintf('\n');
    fprintf('================================================================\n');
    fprintf('   REALIZANDO CÁLCULOS...\n');
    fprintf('================================================================\n');
    
    % Número de onda no vácuo
    k0 = 2 * pi / lambda;
    
    % Componentes do número de onda (para modos E_{pq}^x)
    % Para o modo fundamental (p=0, q=0), usar valores pequenos não-zero
    if m == 0
        kx = pi / (2 * a);  % Aproximação para o modo fundamental
    else
        kx = m * pi / (2 * a);
    end
    
    if n_modo == 0
        ky = pi / (2 * b);
    else
        ky = n_modo * pi / (2 * b);
    end
    
    % Constante de propagação beta
    beta_squared = k0^2 * n1^2 - kx^2 - ky^2;
    
    if beta_squared <= 0
        fprintf('\n*** AVISO: Beta^2 é negativo! ***\n');
        fprintf('Isso indica que o modo pode estar abaixo do cutoff.\n');
        fprintf('Considere reduzir os números modais p e/ou q.\n\n');
        beta = sqrt(abs(beta_squared));
        beta_e_real = 0;
    else
        beta = sqrt(beta_squared);
        beta_e_real = 1;
    end
    
    % Constantes de decaimento
    gamma_x_squared = kx^2 + beta^2 - k0^2 * n2^2;
    gamma_y_squared = ky^2 + beta^2 - k0^2 * n2^2;
    
    if gamma_x_squared <= 0
        gamma_x = sqrt(abs(gamma_x_squared));
        fprintf('AVISO: gamma_x^2 é negativo. O campo pode não decair adequadamente em x.\n');
    else
        gamma_x = sqrt(gamma_x_squared);
    end
    
    if gamma_y_squared <= 0
        gamma_y = sqrt(abs(gamma_y_squared));
        fprintf('AVISO: gamma_y^2 é negativo. O campo pode não decair adequadamente em y.\n');
    else
        gamma_y = sqrt(gamma_y_squared);
    end
    
    % Cálculo do índice efetivo
    n_eff = beta / k0;
    
    % Constantes de amplitude (para o modo E_{pq}^x)
    C1 = 1.0;  % Amplitude no núcleo
    
    if abs(ky) > 1e-10
        C2 = C1 * cos(ky * b);
        C4 = C1 * cos(ky * b);
    else
        C2 = C1;
        C4 = C1;
    end
    
    if abs(kx) > 1e-10
        C3 = C1 * cos(kx * a);
        C5 = C1 * cos(kx * a);
    else
        C3 = C1;
        C5 = C1;
    end
    
    % ====================================================================
    %  GERAÇÃO DA MALHA PARA PLOTAGEM
    % ====================================================================
    
    % Limites da janela de visualização
    x_max = extensao * a;
    y_max = extensao * b;
    
    x_vec = linspace(-x_max, x_max, resolucao);
    y_vec = linspace(-y_max, y_max, resolucao);
    
    [X, Y] = meshgrid(x_vec, y_vec);
    
    % ====================================================================
    %  CÁLCULO DO CAMPO ELÉTRICO
    % ====================================================================
    
    fprintf('Calculando a distribuição do campo elétrico...\n');
    
    % Inicialização do campo
    if polarizacao == 1
        Campo = zeros(size(X));  % Modo TE: E_x
    else
        Campo = zeros(size(X));  % Modo TM: E_y
    end
    
    % Cálculo do campo em cada ponto da malha
    for i = 1:length(x_vec)
        for j = 1:length(y_vec)
            x_point = X(i, j);
            y_point = Y(i, j);
            
            % Determina a região e calcula o campo
            if abs(x_point) <= a && abs(y_point) <= b
                % REGIÃO 1 (Núcleo)
                if polarizacao == 1
                    Campo(i, j) = C1 * cos(kx * x_point) * cos(ky * y_point);
                else
                    Campo(i, j) = C1 * cos(kx * x_point) * cos(ky * y_point);
                end
                
            elseif abs(x_point) <= a && y_point > b
                % REGIÃO 2 (Acima do núcleo)
                if polarizacao == 1
                    Campo(i, j) = C2 * cos(kx * x_point) * exp(-gamma_y * (y_point - b));
                else
                    Campo(i, j) = C2 * cos(kx * x_point) * exp(-gamma_y * (y_point - b));
                end
                
            elseif abs(x_point) <= a && y_point < -b
                % REGIÃO 4 (Abaixo do núcleo)
                if polarizacao == 1
                    Campo(i, j) = C4 * cos(kx * x_point) * exp(gamma_y * (y_point + b));
                else
                    Campo(i, j) = C4 * cos(kx * x_point) * exp(gamma_y * (y_point + b));
                end
                
            elseif x_point > a && abs(y_point) <= b
                % REGIÃO 3 (À direita do núcleo)
                if polarizacao == 1
                    Campo(i, j) = C3 * exp(-gamma_x * (x_point - a)) * cos(ky * y_point);
                else
                    Campo(i, j) = C3 * exp(-gamma_x * (x_point - a)) * cos(ky * y_point);
                end
                
            elseif x_point < -a && abs(y_point) <= b
                % REGIÃO 5 (À esquerda do núcleo)
                if polarizacao == 1
                    Campo(i, j) = C5 * exp(gamma_x * (x_point + a)) * cos(ky * y_point);
                else
                    Campo(i, j) = C5 * exp(gamma_x * (x_point + a)) * cos(ky * y_point);
                end
                
            else
                % REGIÕES DOS CANTOS (desprezadas no método de Marcatili)
                Campo(i, j) = 0;
            end
        end
    end
    
    % Normalização do campo para visualização
    Campo = Campo / max(abs(Campo(:)));
    
    % ====================================================================
    %  EXIBIÇÃO DOS RESULTADOS NUMÉRICOS
    % ====================================================================
    
    fprintf('\n');
    fprintf('================================================================\n');
    fprintf('   RESULTADOS NUMÉRICOS\n');
    fprintf('================================================================\n');
    fprintf('\n');
    
    fprintf('--- PARÂMETROS DO GUIA ---\n');
    fprintf('Largura do núcleo (2a)        : %.3f µm\n', 2*a*1e6);
    fprintf('Altura do núcleo (2b)         : %.3f µm\n', 2*b*1e6);
    fprintf('Comprimento de onda (λ)       : %.3f µm\n', lambda*1e6);
    fprintf('Índice do núcleo (n1)         : %.4f\n', n1);
    fprintf('Índice do revestimento (n2)   : %.4f\n', n2);
    fprintf('Diferença relativa (Δ)        : %.4f %%\n', (n1^2 - n2^2)/(2*n1^2)*100);
    fprintf('\n');
    
    fprintf('--- PARÂMETROS DO MODO ---\n');
    if polarizacao == 1
        fprintf('Modo: TE_{%d%d}^x (E_x)\n', m, n_modo);
    else
        fprintf('Modo: TE_{%d%d}^y (E_y)\n', m, n_modo);
    end
    fprintf('kx (componente x do nº de onda): %.3e rad/m\n', kx);
    fprintf('ky (componente y do nº de onda): %.3e rad/m\n', ky);
    fprintf('\n');
    
    fprintf('--- CONSTANTES DE PROPAGAÇÃO ---\n');
    if beta_e_real
        fprintf('Constante de propagação (β)   : %.3e rad/m\n', beta);
        fprintf('Índice efetivo (n_eff)        : %.6f\n', n_eff);
        if n_eff >= n2 && n_eff <= n1
            fprintf('Status: Modo guiado (n2 ≤ n_eff ≤ n1)\n');
        else
            fprintf('Status: AVISO - Índice efetivo fora da faixa esperada!\n');
        end
    else
        fprintf('Constante de propagação (β)   : Imaginária (modo cutoff)\n');
        fprintf('Parte real de β               : %.3e rad/m\n', beta);
    end
    fprintf('\n');
    
    fprintf('--- CONSTANTES DE DECAIMENTO ---\n');
    fprintf('γx (decaimento em x)            : %.3e m^{-1}\n', gamma_x);
    fprintf('γy (decaimento em y)            : %.3e m^{-1}\n', gamma_y);
    fprintf('\n');
    
    % Cálculo da frequência normalizada V
    V = k0 * a * sqrt(n1^2 - n2^2);
    fprintf('--- FREQUÊNCIA NORMALIZADA ---\n');
    fprintf('Parâmetro V                     : %.4f\n', V);
    if V < pi/2
        fprintf('Status: Região de corte para modos de ordem superior\n');
    elseif V < pi
        fprintf('Status: Região de modo único aproximado\n');
    else
        fprintf('Status: Região multimodo\n');
    end
    fprintf('\n');
    
    % ====================================================================
    %  GERAÇÃO DOS GRÁFICOS
    % ====================================================================
    
    fprintf('Gerando gráficos...\n');
    
    % Cria figura com layout organizado
    figure('Name', sprintf('Método de Marcatili - Modo TE_{%d%d}', m, n_modo), ...
           'Position', [50, 50, 1200, 800], 'Color', 'white');
    
    % GRÁFICO 1: Distribuição 2D do campo elétrico
    subplot(2, 2, 1);
    imagesc(x_vec * 1e6, y_vec * 1e6, Campo');
    axis equal tight;
    colormap('jet');
    colorbar;
    if polarizacao == 1
        title(sprintf('Distribuição de E_x - Modo TE_{%d%d}', m, n_modo), 'FontSize', 12);
    else
        title(sprintf('Distribuição de E_y - Modo TE_{%d%d}', m, n_modo), 'FontSize', 12);
    end
    xlabel('x (μm)', 'FontSize', 11);
    ylabel('y (μm)', 'FontSize', 11);
    hold on;
    % Desenha o contorno do núcleo
    rectangle('Position', [-a*1e6, -b*1e6, 2*a*1e6, 2*b*1e6], ...
              'EdgeColor', 'white', 'LineWidth', 2, 'LineStyle', '--');
    hold off;
    
    % GRÁFICO 2: Corte transversal em y = 0 (campo vs x)
    subplot(2, 2, 2);
    [~, idx_y0] = min(abs(y_vec));
    plot(x_vec * 1e6, Campo(:, idx_y0), 'b-', 'LineWidth', 2);
    grid on;
    xlabel('x (μm)', 'FontSize', 11);
    if polarizacao == 1
        ylabel('E_x (u.a.)', 'FontSize', 11);
        title(sprintf('Corte em y = 0 - Modo TE_{%d%d}', m, n_modo), 'FontSize', 12);
    else
        ylabel('E_y (u.a.)', 'FontSize', 11);
        title(sprintf('Corte em y = 0 - Modo TE_{%d%d}', m, n_modo), 'FontSize', 12);
    end
    xlim([-extensao*a*1e6, extensao*a*1e6]);
    ylim([-1.1, 1.1]);
    hold on;
    % Indica as bordas do núcleo
    line([-a*1e6, -a*1e6], [-1.1, 1.1], 'Color', 'r', 'LineStyle', '--', 'LineWidth', 1.5);
    line([a*1e6, a*1e6], [-1.1, 1.1], 'Color', 'r', 'LineStyle', '--', 'LineWidth', 1.5);
    hold off;
    
    % GRÁFICO 3: Corte transversal em x = 0 (campo vs y)
    subplot(2, 2, 3);
    [~, idx_x0] = min(abs(x_vec));
    plot(y_vec * 1e6, Campo(idx_x0, :), 'r-', 'LineWidth', 2);
    grid on;
    xlabel('y (μm)', 'FontSize', 11);
    if polarizacao == 1
        ylabel('E_x (u.a.)', 'FontSize', 11);
        title(sprintf('Corte em x = 0 - Modo TE_{%d%d}', m, n_modo), 'FontSize', 12);
    else
        ylabel('E_y (u.a.)', 'FontSize', 11);
        title(sprintf('Corte em x = 0 - Modo TE_{%d%d}', m, n_modo), 'FontSize', 12);
    end
    xlim([-extensao*b*1e6, extensao*b*1e6]);
    ylim([-1.1, 1.1]);
    hold on;
    % Indica as bordas do núcleo
    line([-b*1e6, -b*1e6], [-1.1, 1.1], 'Color', 'r', 'LineStyle', '--', 'LineWidth', 1.5);
    line([b*1e6, b*1e6], [-1.1, 1.1], 'Color', 'r', 'LineStyle', '--', 'LineWidth', 1.5);
    hold off;
    
    % GRÁFICO 4: Visualização 3D do campo
    subplot(2, 2, 4);
    surf(x_vec * 1e6, y_vec * 1e6, Campo', 'EdgeColor', 'none', 'FaceAlpha', 0.9);
    colormap('jet');
    colorbar;
    view(45, 30);
    if polarizacao == 1
        title(sprintf('Visualização 3D - Modo TE_{%d%d}', m, n_modo), 'FontSize', 12);
    else
        title(sprintf('Visualização 3D - Modo TE_{%d%d}', m, n_modo), 'FontSize', 12);
    end
    xlabel('x (μm)', 'FontSize', 11);
    ylabel('y (μm)', 'FontSize', 11);
    zlabel('Campo (u.a.)', 'FontSize', 11);
    
    % Ajusta o espaçamento entre subplots
    sgtitle(sprintf('Análise pelo Método de Marcatili - λ = %.2f μm, n_eff = %.6f', ...
            lambda*1e6, n_eff), 'FontSize', 14, 'FontWeight', 'bold');
    
    % ====================================================================
    %  FIGURA ADICIONAL: PERFIL DE INTENSIDADE
    % ====================================================================
    
    figure('Name', 'Perfil de Intensidade Óptica', 'Position', [100, 100, 1000, 800], 'Color', 'white');
    
    % Intensidade (proporcional ao quadrado do campo)
    Intensidade = Campo.^2;
    
    subplot(2, 2, 1);
    imagesc(x_vec * 1e6, y_vec * 1e6, Intensidade');
    axis equal tight;
    colormap('hot');
    colorbar;
    title('Distribuição de Intensidade (|E|^2)', 'FontSize', 12);
    xlabel('x (μm)', 'FontSize', 11);
    ylabel('y (μm)', 'FontSize', 11);
    hold on;
    rectangle('Position', [-a*1e6, -b*1e6, 2*a*1e6, 2*b*1e6], ...
              'EdgeColor', 'cyan', 'LineWidth', 2, 'LineStyle', '--');
    hold off;
    
    subplot(2, 2, 2);
    % Corte de intensidade em y=0
    plot(x_vec * 1e6, Intensidade(:, idx_y0), 'b-', 'LineWidth', 2);
    grid on;
    title('Perfil de Intensidade - Corte em y = 0', 'FontSize', 12);
    xlabel('x (μm)', 'FontSize', 11);
    ylabel('Intensidade (u.a.)', 'FontSize', 11);
    xlim([-extensao*a*1e6, extensao*a*1e6]);
    hold on;
    line([-a*1e6, -a*1e6], [0, 1], 'Color', 'r', 'LineStyle', '--');
    line([a*1e6, a*1e6], [0, 1], 'Color', 'r', 'LineStyle', '--');
    hold off;
    
    subplot(2, 2, 3);
    % Corte de intensidade em x=0
    plot(y_vec * 1e6, Intensidade(idx_x0, :), 'r-', 'LineWidth', 2);
    grid on;
    title('Perfil de Intensidade - Corte em x = 0', 'FontSize', 12);
    xlabel('y (μm)', 'FontSize', 11);
    ylabel('Intensidade (u.a.)', 'FontSize', 11);
    xlim([-extensao*b*1e6, extensao*b*1e6]);
    hold on;
    line([-b*1e6, -b*1e6], [0, 1], 'Color', 'b', 'LineStyle', '--');
    line([b*1e6, b*1e6], [0, 1], 'Color', 'b', 'LineStyle', '--');
    hold off;
    
    subplot(2, 2, 4);
    % Contorno da intensidade
    contour(x_vec * 1e6, y_vec * 1e6, Intensidade', 20, 'LineWidth', 1);
    axis equal;
    colorbar;
    title('Curvas de Nível da Intensidade', 'FontSize', 12);
    xlabel('x (μm)', 'FontSize', 11);
    ylabel('y (μm)', 'FontSize', 11);
    hold on;
    rectangle('Position', [-a*1e6, -b*1e6, 2*a*1e6, 2*b*1e6], ...
              'EdgeColor', 'k', 'LineWidth', 2, 'LineStyle', '--');
    hold off;
    
    sgtitle(sprintf('Perfil de Intensidade - Modo TE_{%d%d}, λ = %.2f μm', m, n_modo, lambda*1e6), ...
            'FontSize', 14, 'FontWeight', 'bold');
    
    % ====================================================================
    %  SALVAMENTO DOS RESULTADOS (OPCIONAL)
    % ====================================================================
    
    fprintf('\n');
    salvar = input('Deseja salvar os gráficos? (s/n) [padrão: n]: ', 's');
    if isempty(salvar)
        salvar = 'n';
    end
    
    if lower(salvar) == 's'
        nome_base = sprintf('Marcatili_TE%d%d_lambda%.2f', m, n_modo, lambda*1e6);
        
        % Salva a primeira figura
        figure(1);
        print('-dpng', '-r300', [nome_base, '_campos.png']);
        fprintf('Figura salva como: %s_campos.png\n', nome_base);
        
        % Salva a segunda figura
        figure(2);
        print('-dpng', '-r300', [nome_base, '_intensidade.png']);
        fprintf('Figura salva como: %s_intensidade.png\n', nome_base);
        
        % Salva os dados numéricos em arquivo
        nome_mat = [nome_base, '_dados.mat'];
        save(nome_mat, 'a', 'b', 'lambda', 'n1', 'n2', 'm', 'n_modo', ...
             'k0', 'kx', 'ky', 'beta', 'n_eff', 'gamma_x', 'gamma_y', 'V', ...
             'x_vec', 'y_vec', 'Campo', 'Intensidade', 'polarizacao');
        fprintf('Dados salvos como: %s\n', nome_mat);
    end
    
    % ====================================================================
    %  FIM DO PROGRAMA
    % ====================================================================
    
    fprintf('\n');
    fprintf('================================================================\n');
    fprintf('   ANÁLISE CONCLUÍDA COM SUCESSO!\n');
    fprintf('================================================================\n');
    fprintf('\n');
    
end