package ma.enset.neuralnetwork.decorator;
import ma.enset.neuralnetwork.model.Layer;
public class NormalizationDecorator extends LayerDecorator {
 public NormalizationDecorator(Layer l){super(l);}
 public double[] forward(double[] x){
  double[] y=decorated.forward(x); double max=0;
  for(double v:y)max=Math.max(max,Math.abs(v));
  if(max!=0)for(int i=0;i<y.length;i++)y[i]/=max;
  return y;
 }
}
