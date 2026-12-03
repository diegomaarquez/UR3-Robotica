clear; clc; close all

%% 1. Constantes UR12e
L_gripper = 0.163; % gripper

a1 = 0;         d1 = 0.1807;              alpha1 = pi/2;  % eslabón 1
a2 = -0.6127;   d2 = 0;                   alpha2 = 0;     % eslabón 2
a3 = -0.57155;  d3 = 0;                   alpha3 = 0;     % eslabón 3
a4 = 0;         d4 = 0.17415;             alpha4 = pi/2;  % eslabón 4
a5 = 0;         d5 = 0.11985;             alpha5 = -pi/2; % eslabón 5
a6 = 0;         d6 = 0.11655 + L_gripper; alpha6 = 0;     % eslabón 6

syms theta1 theta2 theta3 theta4 theta5 theta6

%% 3. Matrices de transformación Denavit Hartenberg
T01 = [cos(theta1), -sin(theta1)*cos(alpha1),  sin(theta1)*sin(alpha1), a1*cos(theta1);
       sin(theta1),  cos(theta1)*cos(alpha1), -cos(theta1)*sin(alpha1), a1*sin(theta1);
             0,                sin(alpha1),              cos(alpha1),        d1;
             0,                    0,                        0,               1        ];

T12 = [cos(theta2), -sin(theta2)*cos(alpha2),  sin(theta2)*sin(alpha2), a2*cos(theta2);
       sin(theta2),  cos(theta2)*cos(alpha2), -cos(theta2)*sin(alpha2), a2*sin(theta2);
             0,                sin(alpha2),              cos(alpha2),        d2;
             0,                    0,                        0,               1        ];

T23 = [cos(theta3), -sin(theta3)*cos(alpha3),  sin(theta3)*sin(alpha3), a3*cos(theta3);
       sin(theta3),  cos(theta3)*cos(alpha3), -cos(theta3)*sin(alpha3), a3*sin(theta3);
             0,                sin(alpha3),              cos(alpha3),        d3;
             0,                    0,                        0,               1        ];

T34 = [cos(theta4), -sin(theta4)*cos(alpha4),  sin(theta4)*sin(alpha4), a4*cos(theta4);
       sin(theta4),  cos(theta4)*cos(alpha4), -cos(theta4)*sin(alpha4), a4*sin(theta4);
             0,                sin(alpha4),              cos(alpha4),        d4;
             0,                    0,                        0,               1        ];

T45 = [cos(theta5), -sin(theta5)*cos(alpha5),  sin(theta5)*sin(alpha5), a5*cos(theta5);
       sin(theta5),  cos(theta5)*cos(alpha5), -cos(theta5)*sin(alpha5), a5*sin(theta5);
             0,                sin(alpha5),              cos(alpha5),        d5;
             0,                    0,                        0,               1        ];

T56 = [cos(theta6), -sin(theta6)*cos(alpha6),  sin(theta6)*sin(alpha6), a6*cos(theta6);
       sin(theta6),  cos(theta6)*cos(alpha6), -cos(theta6)*sin(alpha6), a6*sin(theta6);
             0,                sin(alpha6),              cos(alpha6),        d6;
             0,                    0,                        0,               1        ];

CD_UR12e = T01 * T12 * T23 * T34 * T45 * T56;

%% 4. Posición del gripper TCP
x_EF = CD_UR12e(1,4);
y_EF = CD_UR12e(2,4);
z_EF = CD_UR12e(3,4);

%% 5. Derivadas parciales para armar J
J11 = diff(x_EF, theta1);
J12 = diff(x_EF, theta2);
J13 = diff(x_EF, theta3);
J14 = diff(x_EF, theta4);
J15 = diff(x_EF, theta5);
J16 = diff(x_EF, theta6);

J21 = diff(y_EF, theta1);
J22 = diff(y_EF, theta2);
J23 = diff(y_EF, theta3);
J24 = diff(y_EF, theta4);
J25 = diff(y_EF, theta5);
J26 = diff(y_EF, theta6);

J31 = diff(z_EF, theta1);
J32 = diff(z_EF, theta2);
J33 = diff(z_EF, theta3);
J34 = diff(z_EF, theta4);
J35 = diff(z_EF, theta5);
J36 = diff(z_EF, theta6);

J = [J11 J12 J13 J14 J15 J16;
     J21 J22 J23 J24 J25 J26;
     J31 J32 J33 J34 J35 J36];

%% 6. hace runa funcion para cargarla en simulink directo
matlabFunction(J, 'File', 'jacobiano_UR12e', 'Vars', {[theta1; theta2; theta3; theta4; theta5; theta6]});
