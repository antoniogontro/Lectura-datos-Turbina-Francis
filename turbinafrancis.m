clc; clear; close all;
rho=1000; %Densidad del agua.
g=9.8;    % Constante de la gravedad.
D=0.05;   %Longitud caracterítica.
dz=0.2;
vesp=[];
Desp=[];
vemb=[];
vembt=[];
xlsx = dir('*.xlsx');
numfile=length(xlsx);
for i=1:numfile
    nombre=xlsx(i).name;
    a=strcmp(nombre,'H_Q_1.xlsx');
    b=strcmp(nombre,'H_Q_2.xlsx');
    mat=xlsread(nombre);
    mat(1:2,:)=[];
    %Cambio de unidades
    mat(:,2)=mat(:,2)*1e-3/60;     %Caudal de l/min -> m^3/s
    mat(:,3:4)=mat(:,3:4)*101325;  % Presión de bar -> Pa
    mat(:,6)=mat(:,6)*2*pi/60;     % Revolciones de rpm -> rad/s

    %Ajuste polinómico
    giro=sort(mat(:,6));
    ppar=polyfit(mat(:,6),mat(:,9),1);
    vpar=polyval(ppar,giro');

    pcaudal=polyfit(mat(:,6),mat(:,2),1);
    vcaudal=polyval(pcaudal,giro');

    pph=polyfit(mat(:,6),mat(:,8),1);
    vph=polyval(pph,giro');

    ppu=polyfit(mat(:,6),mat(:,10),2);
    vpu=polyval(ppu,giro');

    prend=polyfit(mat(:,6),mat(:,11),2);
    vrend=polyval(prend,giro');

    %Numeros adimensionales
    Hn=(mat(:,3)-mat(:,4))./(g*rho)+dz;
    pigiro=(mat(:,6).*D)./sqrt(g.*Hn);
    pipar=mat(:,9)./(Hn.*(rho*g*D^3));
    pipu=mat(:,10)./(rho*D^2*(g.*Hn).^(3/4));
    piph=mat(:,8)./(rho*D^2*(g.*Hn).^(3/4));
    pirend=mat(:,10)./mat(:,8)*100;
        
    %Velocidad específica y diámetro específico
    [~,pos]=max(mat(:,11));
    vopt=mat(pos,6);
    qopt=mat(pos,2);
    Hnopt=(mat(pos,3)-mat(pos,4))/(g*rho);
    vesp=[vesp;vopt*(sqrt(qopt)/(g*Hnopt)^(3/4))];
        
    Desp=[Desp;D*(g*Hnopt).^(1/4)/sqrt(qopt)];
        
    %Velocidad de embalamiento
    vemb=[vemb;max(mat(:,6))];
    vembt=[vembt;vopt*((3/2)+(mean(vesp)/4))];
    if a==false && b==false
        %Gráficas
        figure(1); hold on; grid on; box on; 
        plot(mat(:,6),mat(:,9),'s'); xlabel('Velocidad de giro (rad/s)'); ylabel('Par (N*m)'); hold on;
        plot(giro,vpar,'b');

        figure(2); hold on; grid on; box on; 
        plot(mat(:,6),mat(:,2),'s'); xlabel('Velocidad de giro (rad/s)'); ylabel('Caudal (m^3/s)'); hold on;
        plot(giro,vcaudal,'b');

        figure(3); hold on; grid on; box on; 
        plot(mat(:,6),mat(:,10),'s'); xlabel('Velocidad de giro (rad/s)'); ylabel('Potencia útil (W)'); hold on;
        plot(giro,vpu,'b');

        figure(4); hold on; box on; grid on; 
        plot(mat(:,6),mat(:,8),'s'); xlabel('Velocidad de giro (rad/s)'); ylabel('Potencia hidráulica (W)'); hold on;
        plot(giro,vph,'b');

        figure(5); hold on; grid on; box on; 
        plot(mat(:,6),mat(:,11),'s'); xlabel('Velocidad de giro (rad/s)'); ylabel('Rendimiento (%)'); hold on;
        plot(giro,vrend,'b');

        figure(6); hold on; box on; grid on;
        plot(pigiro,pipar,'d'); xlabel('\Pi_{\Omega}'); ylabel('\Pi_{\Gamma}');

        figure(7); hold on; grid on; box on; 
        plot(pigiro,pipu,'d'); xlabel('\Pi_{\Omega}'); ylabel('\Pi_{Wu}');

        figure(8); hold on; box on; grid on;
        plot(pigiro,piph,'d'); xlabel('\Pi_{\Omega}'); ylabel('\Pi_{Wh}');

        figure(9); hold on; box on; grid on;
        plot(pigiro,mat(:,11),'d'); xlabel('\Pi_{\Omega}'); ylabel('\Pi_{\eta}');
    else
        q=sort(mat(:,2));
        pp=polyfit(mat(:,2),Hn,2);
        pval=polyval(pp,q);
        figure(10); hold on; grid on; box on;
        plot(mat(:,2),Hn,'o'); xlabel('Caudal (m^3/s)'); ylabel('Altura neta (m)'); hold on;
        plot(q,pval,'g');
    end
end
disp('Velocidad especifica media')
disp(vesp)
disp('Diámetro específico')
disp(Desp)
disp('Velocidad de embalamiento experimental')
disp(vemb)
disp('Velocidad de embalamiento teórica')
disp(vembt)
