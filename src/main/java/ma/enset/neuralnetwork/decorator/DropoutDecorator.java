package ma.enset.neuralnetwork.decorator;
import ma.enset.neuralnetwork.model.Layer;
import java.util.Random;
public class DropoutDecorator extends LayerDecorator {
 private final double probability; private final Random random=new Random();
 public DropoutDecorator(Layer l,double p){super(l);if(p<0||p>=1)throw new IllegalArgumentException("p must be in [0,1)");probability=p;}
 public double[] forward(double[] x){double[] y=decorated.forward(x);for(int i=0;i<y.length;i++)if(random.nextDouble()<probability)y[i]=0;return y;}
}
