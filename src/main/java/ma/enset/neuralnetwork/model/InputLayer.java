package ma.enset.neuralnetwork.model;
public class InputLayer implements Layer {
 private final int size;
 public InputLayer(int size){if(size<1)throw new IllegalArgumentException();this.size=size;}
 public int size(){return size;}
 public double[] forward(double[] x){if(x.length!=size)throw new IllegalArgumentException("Expected "+size+" inputs");return java.util.Arrays.copyOf(x,x.length);}
}
