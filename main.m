% This code is based on "Infrared Patch Image(IPI) for Small Target Detect"
% The origin source code is by Gao Chenqiang in IEEE Trans on IP(Image Processing)
% The improved code is writed by Liang Pengyu in Nankai University, Tianjin
% Be created in Artifical Intelligence College of Nankai University
% The origin source:https://github.com/gaocq/IPI-for-small-target-detection


clc;
clear;
close all;
stas = cell(1,5);
stas_1 = cell(1,5);
strDir = 'images/';
strDir1 = 'results/';
files = {'1.png', '2.png', '3.png', '4.png', '5.png'};
opt.dw = 40;
opt.dh = 40;
opt.x_step = 10;
opt.y_step = 10;
figure('units','normalized','outerposition',[0 0 1 1]);
for i=1:length(files)
    fprintf('%d/%d: %s\n', length(files), i, files{i});
    I = imread([strDir files{i}]);
    if size(I,3) == 3
        I = rgb2gray(I);
    end
    [A, E] = winRPCA_median(I, opt);
    maxv = max(max(double(I)));
    A = uint8( mat2gray(A) * maxv );
    E = uint8( mat2gray(E) * 255 );
    %% show results
    hold on;
    p = strcat('Image-',num2str(i));
    subplot(4, length(files), i), imshow(I), title(p);
    if i==1
        ylabel('Original Image');
    end
    subplot(4, length(files), length(files)+i), imshow(A);
    if i==1
        ylabel('Background Image');
    end
    subplot(4, length(files), 2*length(files)+i), imshow(E) ;
    if i==1
        ylabel('Target Image');
    end
    meshed = E;
    y = coordinate(meshed);
    stas{1,i} = y;
    stas_1{1,i} = round(y);
    subplot(4, length(files), 3*length(files)+i), imshow(meshed) ;
    hold on;
    plot(y(:,1),y(:,2),'ro');
    if i==1
        ylabel('Target Detect');
    end
    %% save into files
    imwrite(E, [strDir1 'E/' files{i}]);
    imwrite(A, [strDir1 'A/' files{i}]);
end
saveas(gcf, './doc/result.png');

%% detect true target and noise

[a b] = size(stas_1{1,1});
out1 = [];
for j=1:4
    for k=1:a
        for m=1:a
            if stas_1{1,1}(k,1)==stas_1{1,j+1}(m,1) && stas_1{1,1}(k,2)==stas_1{1,j+1}(m,2)
                out1=[out1;stas{1,1}(k,:)];
            end
        end
    end
end
disp('the same of the axis in other 4 images are');
disp(out1);
figure('units','normalized','outerposition',[0 0 1 1]);
figure(2);
for d=1:5
    subplot(1,5,d);
    final_result = imread([strDir1 'E/' files{d}]);
    imshow(final_result);
    hold on;
    plot(out1(1,1),out1(1,2),'go');
end
saveas(gcf, './doc/result_1.png');

%% Restore all images

final_result_1 = imread([strDir1 'E/' files{1}]);
bw_T=graythresh(final_result_1);
bw_fr=imbinarize(final_result_1,bw_T);
bw_stas=regionprops(bw_fr,'centroid','area');
whole_black=ones(7,7)*12;
final_result_1(round(out1(1,2))-3:round(out1(1,2))+3,round(out1(1,1))-3:round(out1(1,1))+3) = whole_black;
origin_result = imread([strDir files{1}]);
restore_result = origin_result - final_result_1;
all_cent=round(cat(1,bw_stas.Centroid));
[tar_x,tar_y]=find(all_cent==[round(out1(1,1)),round(out1(1,2))]);
all_cent_1=[all_cent(1:tar_x(1)-1,:);all_cent(tar_x(1)+1:end,:)];
[cent_x,cent_y]=size(all_cent_1);
for v=1:cent_x
    restore_result(all_cent_1(v,2)-4:all_cent_1(v,2)+4,all_cent_1(v,1)-4:all_cent_1(v,1)+4) = sum(sum(restore_result(all_cent_1(v,2)+8:all_cent_1(v,2)+12,all_cent_1(v,1)+8:all_cent_1(v,1)+12)))/25;
end
figure(3);
imshow(restore_result);
imwrite(restore_result,'./doc/result_12.png');
saveas(gcf, './doc/result_11.png');

