function y=coordinate(img)
% img=imread(x);
% gray_img = rgb2gray(img); 
T = graythresh(img);
bw_img = im2bw(img, T);
[width,height]=size(bw_img);
stats = regionprops(bw_img,'centroid');
centroids = cat(1,stats.Centroid);
y = centroids;
% imshow(img);
% hold on
% plot(centroids(:,1),centroids(:,2),'ro');