function Proyecto_Corrosion_GUI
clc; close all;

% PROYECTO DIGITAL
% Simulación y Control de Corrosión

fig = uifigure('Name','Proyecto Digital: Simulación y Control de Corrosión', ...
    'Position',[80 60 1300 720], ...
    'Color',[0.94 0.96 0.98]);

uilabel(fig,'Text','Proyecto Digital: Simulación y Control de Corrosión', ...
    'Position',[340 670 650 35], ...
    'FontSize',24, ...
    'FontWeight','bold', ...
    'FontColor',[0 0 0]);

tabs = uitabgroup(fig,'Position',[20 20 1260 630]);

tab1 = uitab(tabs,'Title','Opción 1 - Celda Galvánica Nernst');
tab2 = uitab(tabs,'Title','Opción 2 - Control de Corrosión');

% -------------------------------
% OPCIÓN 1: ECUACIÓN DE NERNST
% -------------------------------

panel1 = uipanel(tab1,'Title','Datos de entrada', ...
    'Position',[20 160 330 420], ...
    'FontSize',15, ...
    'FontWeight','bold', ...
    'BackgroundColor',[1 1 1]);

lbl(panel1,'E° ánodo (V):',25,330);
Eanodo = campo(panel1,190,330,-0.76);

lbl(panel1,'E° cátodo (V):',25,285);
Ecatodo = campo(panel1,190,285,0.34);

lbl(panel1,'[Ánodo] inicial (M):',25,240);
Canodo = campo(panel1,190,240,1);

lbl(panel1,'[Cátodo] inicial (M):',25,195);
Ccatodo = campo(panel1,190,195,1);

lbl(panel1,'Electrones n:',25,150);
nElec = campo(panel1,190,150,2);

uibutton(panel1,'Text','CALCULAR NERNST', ...
    'Position',[75 75 180 40], ...
    'FontWeight','bold', ...
    'FontSize',13, ...
    'ButtonPushedFcn',@calcularNernst);

res1 = uipanel(tab1,'Title','Resultados', ...
    'Position',[20 20 380 120], ...
    'FontSize',15, ...
    'FontWeight','bold', ...
    'BackgroundColor',[1 1 1]);

rN1 = resultado(res1,'E° celda = ',20,75);
rN2 = resultado(res1,'Q equilibrio = ',20,45);
rN3 = resultado(res1,'Concentraciones finales = ',20,15);

ax1 = uiaxes(tab1,'Position',[470 120 600 380], ...
    'BackgroundColor',[1 1 1], ...
    'XColor',[0 0 0], ...
    'YColor',[0 0 0]);

title(ax1,'E_{celda} vs log_{10}(Q)');
xlabel(ax1,'log_{10}(Q)');
ylabel(ax1,'E_{celda} (V)');
grid(ax1,'on');

% -------------------------------
% OPCIÓN 2: CONTROL DE CORROSIÓN
% -------------------------------

panel2 = uipanel(tab2,'Title','Datos de entrada', ...
    'Position',[20 120 350 450], ...
    'FontSize',15, ...
    'FontWeight','bold', ...
    'BackgroundColor',[1 1 1]);

lbl(panel2,'Longitud del tanque L (m):',25,365);
L = campo(panel2,220,365,2);

lbl(panel2,'Diámetro D (m):',25,320);
D = campo(panel2,220,320,1);

lbl(panel2,'Espesor inicial (mm):',25,275);
e0 = campo(panel2,220,275,10);

lbl(panel2,'Espesor crítico xcrit (mm):',25,230);
xcrit = campo(panel2,220,230,3);

lbl(panel2,'Corrosión baja (mm/año):',25,185);
cr1 = campo(panel2,220,185,0.03);

lbl(panel2,'Corrosión media (mm/año):',25,140);
cr2 = campo(panel2,220,140,0.07);

lbl(panel2,'Corrosión alta (mm/año):',25,95);
cr3 = campo(panel2,220,95,0.12);

uibutton(panel2,'Text','CALCULAR CORROSIÓN', ...
    'Position',[70 35 210 40], ...
    'FontWeight','bold', ...
    'FontSize',13, ...
    'ButtonPushedFcn',@calcularCorrosion);

res2 = uipanel(tab2,'Title','Resultados', ...
    'Position',[20 20 380 80], ...
    'FontSize',15, ...
    'FontWeight','bold', ...
    'BackgroundColor',[1 1 1]);

rC1 = resultado(res2,'Área húmeda total = ',20,35);
rC2 = resultado(res2,'Vida útil = ',20,10);

ax2 = uiaxes(tab2,'Position',[470 120 600 380], ...
    'BackgroundColor',[1 1 1], ...
    'XColor',[0 0 0], ...
    'YColor',[0 0 0]);

title(ax2,'Espesor de pared vs Tiempo');
xlabel(ax2,'Tiempo (años)');
ylabel(ax2,'Espesor de pared (mm)');
grid(ax2,'on');

% -------------------------------
% FUNCIÓN PARA CALCULAR NERNST
% -------------------------------

    function calcularNernst(~,~)

        Ea = Eanodo.Value;
        Ec = Ecatodo.Value;
        Ca0 = Canodo.Value;
        Cc0 = Ccatodo.Value;
        n = nElec.Value;

        if Ca0 <= 0 || Cc0 <= 0 || n <= 0
            uialert(fig,'Los valores no pueden ser menores que cero :(','Error');
            return;
        end

        E0 = Ec - Ea;

        logQeq = (n * E0) / 0.0592;
        Qeq = 10^logQeq;

        Cc_final = (Ca0 + Cc0) / (1 + Qeq);
        Ca_final = Qeq * Cc_final;

        xMin = min(-5,logQeq - 5);
        xMax = max(5,logQeq + 5);

        logQ = linspace(xMin,xMax,500);

        E = E0 - (0.0592/n).*logQ;

        cla(ax1);
        plot(ax1,logQ,E,'b','LineWidth',2.2);
        hold(ax1,'on');

        yline(ax1,0,'--r','0 V','LineWidth',1.8);
        plot(ax1,logQeq,0,'ko','MarkerFaceColor','k','MarkerSize',8);

        title(ax1,'E_{celda} vs log_{10}(Q)');
        xlabel(ax1,'log_{10}(Q)');
        ylabel(ax1,'E_{celda} (V)');
        grid(ax1,'on');

        legend(ax1,'E_{celda}','Línea 0 V','Equilibrio','Location','best');

        rN1.Text = sprintf('E° celda = %.4f V',E0);
        rN2.Text = sprintf('Q equilibrio = %.4e',Qeq);
        rN3.Text = sprintf('[Ánodo]f = %.4f M  |  [Cátodo]f = %.4e M', ...
            Ca_final,Cc_final);
    end

% -------------------------------
% FUNCIÓN PARA CALCULAR CORROSIÓN
% -------------------------------

    function calcularCorrosion(~,~)

        Lval = L.Value;
        Dval = D.Value;
        eInicial = e0.Value;
        eCrit = xcrit.Value;
        tasas = [cr1.Value cr2.Value cr3.Value];

        if Lval <= 0 || Dval <= 0 || eInicial <= 0 || eCrit <= 0 || any(tasas <= 0)
            uialert(fig,'¿Otra vez? Recuerda que los valores no pueden ser menores que cero.','Error');
            return;
        end

        areaLateral = pi * Dval * Lval;
        areaTapas = 2 * pi * (Dval/2)^2;
        areaTotal = areaLateral + areaTapas;

        t = linspace(0,100,500);

        colores = [0 0.6 0; 1 0.5 0; 1 0 0];
        nombres = {'Corrosión baja','Corrosión media','Corrosión alta'};

        cla(ax2);
        hold(ax2,'on');

        vidas = zeros(1,3);

        for i = 1:3

            espesor = eInicial - tasas(i).*t;

            plot(ax2,t,espesor,'Color',colores(i,:),'LineWidth',2.2);

            vidas(i) = (eInicial - eCrit) / tasas(i);

            if vidas(i) >= 0 && vidas(i) <= 100
                plot(ax2,vidas(i),eCrit,'kx','MarkerSize',12,'LineWidth',2.5);
            end
        end

        yline(ax2,eCrit,':k','x_{crit}','LineWidth',2);

        title(ax2,'Espesor de pared vs Tiempo');
        xlabel(ax2,'Tiempo (años)');
        ylabel(ax2,'Espesor de pared (mm)');
        xlim(ax2,[0 100]);
        grid(ax2,'on');

        legend(ax2,[nombres {'Espesor crítico','Punto de falla'}],'Location','best');

        rC1.Text = sprintf('Área húmeda total = %.4f m²',areaTotal);
        rC2.Text = sprintf('Vida útil: baja %.2f años | media %.2f años | alta %.2f años', ...
            vidas(1),vidas(2),vidas(3));
    end
end

% -------------------------------
% FUNCIONES PEQUEÑAS PARA ORDENAR EL DISEÑO
% -------------------------------

function lbl(parent,texto,x,y)
uilabel(parent,'Text',texto, ...
    'Position',[x y 190 25], ...
    'FontSize',13, ...
    'FontColor',[0 0 0]);
end

function c = campo(parent,x,y,valor)
c = uieditfield(parent,'numeric', ...
    'Position',[x y 100 28], ...
    'Value',valor, ...
    'FontSize',13, ...
    'BackgroundColor',[1 1 1], ...
    'FontColor',[0 0 0]);
end

function r = resultado(parent,texto,x,y)
r = uilabel(parent,'Text',texto, ...
    'Position',[x y 350 25], ...
    'FontSize',13, ...
    'FontColor',[0 0 0]);
end

% -------------------------------
% Fin del programa.
% -------------------------------