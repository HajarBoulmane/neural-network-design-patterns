package ma.enset.neuralnetwork.activation;
public class SoftMax implements VectorActivationFunction {
 public double[] activate(double[] x) {
  if(x==null || x.length==0) throw new IllegalArgumentException("Empty vector");
  double max=java.util.Arrays.stream(x).max().orElse(0), sum=0;
  double[] y=new double[x.length];
  for(int i=0;i<x.length;i++){ y[i]=Math.exp(x[i]-max); sum+=y[i]; }
  for(int i=0;i<y.length;i++) y[i]/=sum;
  return y;
 }
}
