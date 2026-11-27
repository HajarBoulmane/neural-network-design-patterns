package ma.enset.neuralnetwork;
import ma.enset.neuralnetwork.activation.*;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
class ActivationPatternsTest {
 @Test void sigmoid(){assertEquals(.5,new Sigmoid().activate(0),1e-9);}
 @Test void identity(){assertEquals(2,new Identity().activate(2),1e-9);}
 @Test void adapter(){assertEquals(Math.tanh(.7),new ActivationAdapter(new OldActivationFunction()).activate(.7),1e-9);}
 @Test void softmaxSumsToOne(){assertEquals(1,java.util.Arrays.stream(new SoftMax().activate(new double[]{1,2,3})).sum(),1e-9);}
}
